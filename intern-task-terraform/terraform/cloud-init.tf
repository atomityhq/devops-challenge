locals {
  cloud_init = "#cloud-config\n${yamlencode({
    users = [
      "default",
      {
        name        = "appadmin"
        shell       = "/bin/bash"
        sudo        = "ALL=(ALL) NOPASSWD:ALL"
        lock_passwd = true
      }
    ]

    package_update = true

    packages = [
      "docker.io",
      "ufw"
    ]

    write_files = [
      {
        path        = "/opt/intern-task-app/Dockerfile"
        permissions = "0644"
        content     = file("${path.module}/../../intern-task-app/Dockerfile")
      },
      {
        path        = "/opt/intern-task-app/app/app.py"
        permissions = "0644"
        content     = file("${path.module}/../../intern-task-app/app/app.py")
      },
      {
        path        = "/etc/systemd/system/intern-task-app.service"
        permissions = "0644"
        content     = <<-EOT
          [Unit]
          Description=Intern Task Application
          Requires=docker.service ufw.service
          After=docker.service ufw.service network-online.target
          Wants=network-online.target

          [Service]
          Type=simple
          ExecStartPre=-/usr/bin/docker rm -f intern-task-app
          ExecStart=/usr/bin/docker run --rm --name intern-task-app --network host --env PORT=${local.app_port} intern-task-app:local
          ExecStop=/usr/bin/docker stop -t 10 intern-task-app
          Restart=always
          RestartSec=5
          TimeoutStopSec=30

          [Install]
          WantedBy=multi-user.target
        EOT
      }
    ]

    runcmd = [
      <<-EOT
        set -eu

        ufw default deny incoming
        ufw default deny routed
        ufw default allow outgoing
        ufw allow ${local.app_port}/tcp
        ufw --force enable

        systemctl enable --now ufw.service
        systemctl enable --now docker.service

        docker build -t intern-task-app:local /opt/intern-task-app

        systemctl daemon-reload
        systemctl enable --now intern-task-app.service
      EOT
    ]
  })}"
}
