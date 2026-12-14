# ==============================================================================
# run_shard.R — Uruchomienie wycinka (sharda) pełnej symulacji CNI
# ==============================================================================
# Użycie (CLI / GitHub Actions):
#   Rscript scripts/run_shard.R --shard=1 --total-shards=12 --reps-tb=100 --reps-mpt=500
#   (opcjonalnie --max-conditions=2 dla szybkiego testu dymnego w chmurze)

source("R/00_setup.R")
check_and_load_packages()
source("R/01_data_generation.R")
source("R/02_estimation_mptinr.R")
source("R/03_estimation_treebugs.R")

# 1. PARSOWANIE ARGUMENTÓW CLI -------------------------------------------------
parse_arg <- function(args, name, default) {
  prefix <- paste0("--", name, "=")
  hit <- grep(paste0("^", prefix), args, value = TRUE)
  if (length(hit) == 0) return(default)
  sub(prefix, "", hit[1])
}

cli_args       <- commandArgs(trailingOnly = TRUE)
shard_id       <- as.integer(parse_arg(cli_args, "shard", "1"))
total_shards   <- as.integer(parse_arg(cli_args, "total-shards", "1"))
n_reps_tb      <- as.integer(parse_arg(cli_args, "reps-tb", "100"))
n_reps_mpt     <- as.integer(parse_arg(cli_args, "reps-mpt", "500"))
max_conditions <- as.integer(parse_arg(cli_args, "max-conditions", "0"))
profile_name   <- parse_arg(cli_args, "profile", "baseline")
out_dir        <- parse_arg(cli_args, "out-dir", "results/full/checkpoints")

stopifnot(
  !is.na(shard_id), shard_id >= 1L, shard_id <= total_shards,
  !is.na(n_reps_tb), n_reps_tb >= 1L,
  !is.na(n_reps_mpt), n_reps_mpt >= n_reps_tb,
  profile_name %in% c("baseline", "high_cn")
)

# 2. SIATKA WARUNKÓW I PROFIL PARAMETRÓW ---------------------------------------
profile_defs <- list(
  baseline = list(seed = 202601L, params = c(C = 0.30, N = 0.40, I = 0.50)),
  high_cn  = list(seed = 202602L, params = c(C = 0.40, N = 0.60, I = 0.50))
)

BASE_SEED   <- profile_defs[[profile_name]]$seed
eqn_file    <- "models/cni.eqn"
cat_order   <- get_mptinr_category_order(eqn_file)
true_params <- profile_defs[[profile_name]]$params

N_grid     <- c(30, 60, 100, 150)
K_grid     <- c(16, 24, 36, 48, 64)
sigma_grid <- c(0.0, 0.25, 0.50)

mcmc_cfg <- list(
  n_iter   = 4000L,
  n_adapt  = 1000L,
  n_burnin = 1500L,
  n_thin   = 2L,
  n_chains = 3L
)

all_conditions <- expand.grid(
  sigma      = sigma_grid,
  N_persons  = N_grid,
  K_dilemmas = K_grid,
  stringsAsFactors = FALSE
)
# Sortujemy rosnąco po N, K, sigma, a potem dzielimy cyklicznie (round-robin),
# dzięki czemu każdy shard dostaje zbalansowany miks małych i dużych N!
all_conditions <- all_conditions[order(all_conditions$N_persons, all_conditions$K_dilemmas, all_conditions$sigma), ]
rownames(all_conditions) <- NULL

shard_mask <- ((seq_len(nrow(all_conditions)) - 1L) %% total_shards) + 1L == shard_id
my_conditions <- all_conditions[shard_mask, , drop = FALSE]
if (max_conditions > 0L && nrow(my_conditions) > max_conditions) {
  my_conditions <- my_conditions[seq_len(max_conditions), , drop = FALSE]
}

dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)

total_cores <- parallel::detectCores(logical = TRUE)
# W środowisku CI (bez pulpitu) możemy użyć wszystkich rdzeni
n_workers <- max(1L, total_cores)

cat(sprintf(
  "=== SHARD %d/%d | PROFIL: %s (C=%.2f, N=%.2f, I=%.2f) ===\nRdzenie: %d | Warunki w tym shardzie: %d | TreeBUGS reps: %d | MPTinR reps: %d\n\n",
  shard_id, total_shards, profile_name,
  true_params["C"], true_params["N"], true_params["I"],
  n_workers, nrow(my_conditions), n_reps_tb, n_reps_mpt
))

# 3. KLASTER RÓWNOLEGŁY --------------------------------------------------------
cl <- parallel::makeCluster(n_workers)
on.exit(try(parallel::stopCluster(cl), silent = TRUE), add = TRUE)

parallel::clusterExport(
  cl,
  varlist = c(
    "CNI_CATEGORY_ORDER", "cni_category_probs", "generate_cni_data",
    "get_mptinr_category_order", "estimate_cni_mptinr", "estimate_cni_treebugs",
    "eqn_file", "cat_order", "true_params", "mcmc_cfg", "n_reps_tb", "profile_name"
  ),
  envir = environment()
)

invisible(parallel::clusterEvalQ(cl, {
  suppressPackageStartupMessages({
    library(MPTinR)
    library(TreeBUGS)
    library(dplyr)
    library(tibble)
  })
  NULL
}))

run_single_replication <- function(r, sig, n_p, k_d, rep_seed) {
  set.seed(rep_seed)

  sim_dat <- generate_cni_data(
    n_persons   = n_p,
    k_dilemmas  = k_d,
    true_params = true_params,
    sigma       = sig
  )

  res_mpt <- estimate_cni_mptinr(
    agg_data    = sim_dat$aggregated_data,
    true_params = true_params,
    eqn_file    = eqn_file,
    cat_order   = cat_order
  ) %>%
    mutate(
      profile     = profile_name,
      sigma       = sig,
      N_persons   = n_p,
      K_dilemmas  = k_d,
      replication = r,
      paired_tb   = (r <= n_reps_tb)
    )

  if (r <= n_reps_tb) {
    res_tb <- estimate_cni_treebugs(
      ind_data           = sim_dat$individual_data,
      true_params        = true_params,
      eqn_file           = eqn_file,
      n_iter             = mcmc_cfg$n_iter,
      n_adapt            = mcmc_cfg$n_adapt,
      n_burnin           = mcmc_cfg$n_burnin,
      n_thin             = mcmc_cfg$n_thin,
      n_chains           = mcmc_cfg$n_chains,
      monitor_individual = FALSE
    ) %>%
      mutate(
        profile     = profile_name,
        sigma       = sig,
        N_persons   = n_p,
        K_dilemmas  = k_d,
        replication = r,
        paired_tb   = TRUE
      )
    return(bind_rows(res_mpt, res_tb))
  }

  res_mpt
}

parallel::clusterExport(cl, varlist = "run_single_replication", envir = environment())

# 4. WYKONANIE WARUNKÓW W SHARDZIE ---------------------------------------------
t_shard <- proc.time()[["elapsed"]]

for (i in seq_len(nrow(my_conditions))) {
  sig <- my_conditions$sigma[i]
  n_p <- my_conditions$N_persons[i]
  k_d <- my_conditions$K_dilemmas[i]

  ckpt_file <- file.path(
    out_dir,
    sprintf("cond_sig%03d_N%03d_K%02d.rds", round(sig * 100), n_p, k_d)
  )

  if (file.exists(ckpt_file)) {
    cat(sprintf("[%02d/%02d] POMINIĘTO: %s\n", i, nrow(my_conditions), basename(ckpt_file)))
    next
  }

  cat(sprintf("[%02d/%02d] sigma = %.2f | N = %3d | K = %2d ... ", i, nrow(my_conditions), sig, n_p, k_d))
  flush.console()
  t0 <- proc.time()[["elapsed"]]

  cond_seed_base <- BASE_SEED + as.integer(round(sig * 100)) * 100000L + n_p * 1000L + k_d * 10L
  rep_results <- parallel::parLapplyLB(
    cl,
    seq_len(n_reps_mpt),
    function(r, sig_, n_p_, k_d_, seed_base_) {
      run_single_replication(r, sig_, n_p_, k_d_, seed_base_ + r)
    },
    sig_       = sig,
    n_p_       = n_p,
    k_d_       = k_d,
    seed_base_ = cond_seed_base
  )

  cond_df <- bind_rows(rep_results)
  saveRDS(cond_df, ckpt_file)

  err_n <- sum(cond_df$status != "ok", na.rm = TRUE)
  cat(sprintf("zapisano (%.1f min | błędy: %d)\n", (proc.time()[["elapsed"]] - t0) / 60, err_n))
  flush.console()
}

cat(sprintf("\nShard %d/%d zakończony w %.1f min.\n", shard_id, total_shards, (proc.time()[["elapsed"]] - t_shard) / 60))
