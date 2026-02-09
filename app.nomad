job "filebrowser" {
  datacenters = ["homelab"]
  type        = "service"

  group "app" {
    count = 1

    network {
      port "http" {
        to = 80
      }
    }

    task "filebrowser" {
      driver = "docker"

      config {
        image = "filebrowser/filebrowser:latest"
        ports = ["http"]
        volumes = [
          "/opt/homelab/services/filebrowser/filebrowser.db:/database/filebrowser.db",
          "/opt/homelab/services/filebrowser/settings.json:/config/settings.json",
          "/mnt/cortex:/srv/Cortex",
          "/mnt/sidecar:/srv/Sidecar",
          "/mnt/storage:/srv/Storage",
          "/opt/homelab:/srv/Homelab"
        ]
      }

      env {
        FB_DATABASE = "/database/filebrowser.db"
        FB_ROOT     = "/srv"
        FB_ADDRESS  = "0.0.0.0"
        FB_PORT     = "80"
      }

      service {
        name = "filebrowser"
        port = "http"
        tags = [
          "traefik.enable=true",
          "traefik.http.routers.filebrowser.rule=Host(`files.lab.sellingtron.com`)",
          "traefik.http.routers.filebrowser.entrypoints=websecure",
          "traefik.http.routers.filebrowser.tls.certresolver=letsencrypt"
        ]
        check {
          type     = "http"
          path     = "/"
          interval = "60s"
          timeout  = "15s"
        }
      }

      resources {
        cpu    = 200
        memory = 256
      }
    }
  }
}
