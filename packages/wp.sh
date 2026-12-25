resolve_wp() {   # WP-CLI (necesita php). El .phar se instala como "wp"
  from_github wp-cli/wp-cli "wp-cli-{v}.phar"
  KIND=bin; CMDS=(wp)
  command -v php >/dev/null || echo "aviso: wp necesita PHP (misbin add php)" >&2
}
