# Nginx para gestionar virtual hosts y SSL
resolve_nginx() {
  # Nginx es gestionado por el sistema (apt/yum en Linux, brew en macOS)
  echo "nginx: gestionado por el sistema"
  KIND=system; CMDS=(sbin/nginx)
}
