#!/usr/bin/env bats
load helpers

setup() {
  setup_repo
  . "$GTM_ROOT/system/lib/config.sh"
}

@test "loads defaults" {
  gtm_load_conf
  [ "$(gtm_products)" = "my-product" ]
  [ "$(gtm_store_mode my-product)" = "files" ]
}

@test "rejects bad product name" {
  set_conf PRODUCTS "Acme Co"
  run gtm_load_conf
  [ "$status" -eq 2 ]
  [[ "$output" == *"os.conf"* ]]
}

@test "rejects reserved product name voices" {
  set_conf PRODUCTS "voices"
  run gtm_load_conf
  [ "$status" -eq 2 ]
  [[ "$output" == *reserved* ]]
}

@test "product var with hyphen" {
  set_conf PRODUCTS "acme acme-cloud"
  set_conf QUIVER_URL_acme_cloud "https://x"
  gtm_load_conf
  [ "$(gtm_product_var acme-cloud QUIVER_URL)" = "https://x" ]
  [ "$(gtm_product_var acme QUIVER_URL)" = "" ]
}

@test "model per job overrides default" {
  set_conf MODEL_weekly_report "opus"
  gtm_load_conf
  [ "$(gtm_model weekly-report)" = "opus" ]
  [ "$(gtm_model rival-intel)" = "sonnet" ]
}

@test "quiver mode per product" {
  set_conf PRODUCTS "acme beta"
  set_conf QUIVER_beta "hosted"
  gtm_load_conf
  [ "$(gtm_store_mode acme)" = "files" ]
  [ "$(gtm_store_mode beta)" = "quiver" ]
}

@test "state root honors override" {
  [ "$(gtm_state)" = "$GTM_STATE_ROOT" ]
}
