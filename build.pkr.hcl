build {
  name = "graphdb-ami"
  sources = [
    "source.amazon-ebs.ubuntu_x86_64",
    "source.amazon-ebs.ubuntu_arm64"
  ]

  provisioner "file" {
    sources = [
      "./files/graphdb.service",
      "./files/graphdb-cluster-proxy.service",
      "./files/install_graphdb.sh",
      "./files/cloudwatch-agent-config.json",
      "./files/prometheus.yaml",
      "./files/graphdb.env"
    ]
    destination = "/var/tmp/"
  }

  provisioner "shell" {
    environment_vars = [
      "GRAPHDB_VERSION=${var.graphdb_version}",
    ]
    # On Ubuntu 25.10+ "sudo" is sudo-rs, which drops the caller env even with -E, so vars are passed as sudo arguments
    execute_command = "sudo env {{ .Vars }} bash '{{ .Path }}'"
    inline          = ["bash /var/tmp/install_graphdb.sh"]
    max_retries     = 3
  }
}
