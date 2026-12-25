# Nginx es gestionado por el sistema (apt/yum en Linux, brew en macOS)
resolve_nginx() {
  echo "nginx: gestionado por el sistema (apt/yum/brew)"
  # No se instala por misbin directamente, use el gestor de paquetes del sistema
  KIND=system; CMDS=()
}
