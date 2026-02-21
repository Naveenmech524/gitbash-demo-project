# 1. Provider బ్లాక్
provider "google" {
  project = "your-gcp-project-id" # మీ ప్రాజెక్ట్ ID ఇవ్వాలి
  region  = "us-central1"
  zone    = "us-central1-a"
}

# 2. Static Public IP
resource "google_compute_address" "static_ip" {
  name = "my-docker-vm-ip"
}

# --- కొత్త మార్పు 1: సర్వీస్ అకౌంట్ క్రియేట్ చేయడం ---
resource "google_service_account" "vm_sa" {
  account_id   = "my-vm-service-account"
  display_name = "VM Service Account for Automation"
}

# 3. VM ఇన్స్టెన్స్ క్రియేషన్
resource "google_compute_instance" "my_advanced_vm" {
  name         = "my-docker-web-server"
  machine_type = "e2-micro"

  boot_disk {
    initialize_params {
      image = "debian-cloud/debian-11"
    }
  }

  network_interface {
    network = "default"
    access_config {
      nat_ip = google_compute_address.static_ip.address
    }
  }

  tags = ["http-server"]

  # --- కొత్త మార్పు 2: VM కి సర్వీస్ అకౌంట్ అటాచ్ చేయడం ---
  service_account {
    email  = google_service_account.vm_sa.email
    scopes = ["cloud-platform"]
  }

  # --- కొత్త మార్పు 3: Docker ఇన్‌స్టాల్ చేసే స్టార్టప్ స్క్రిప్ట్ ---
  metadata_startup_script = <<-EOF
    #!/bin/bash
    apt-get update
    # Docker ఇన్‌స్టాలేషన్
    apt-get install -y docker.io
    systemctl start docker
    systemctl enable docker
    # Docker కంటైనర్ రన్ చేయడం
    docker run -d -p 80:80 --name my-nginx nginx
  EOF
}

# 4. ఫైర్‌వాల్ రూల్ (Port 80 ని ఓపెన్ చేయడానికి)
resource "google_compute_firewall" "allow_http" {
  name    = "allow-http-traffic"
  network = "default"

  allow {
    protocol = "tcp"
    ports    = ["80"]
  }

  source_ranges = ["0.0.0.0/0"]
  target_tags   = ["http-server"]
}

# 5. అవుట్‌పుట్ బ్లాక్
output "web_server_public_ip" {
  description = "మీ Docker సర్వర్ పబ్లిక్ IP ఇక్కడ కాపీ చేసుకోండి:"
  value       = google_compute_address.static_ip.address
}