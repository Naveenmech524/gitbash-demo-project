# 1. Provider బ్లాక్
provider "google" {
  project = "your-gcp-project-id" # మీ ప్రాజెక్ట్ ID ఇవ్వాలి
  region  = "us-central1"
  zone    = "us-central1-a"
}

# --- కొత్త మార్పు 1: Static Public IP ని క్రియేట్ చేయడం ---
resource "google_compute_address" "static_ip" {
  name = "my-web-server-static-ip"
}

# 2. VM ఇన్స్టెన్స్ క్రియేషన్
resource "google_compute_instance" "my_advanced_vm" {
  name         = "my-telugu-web-server"
  machine_type = "e2-micro"

  boot_disk {
    initialize_params {
      image = "debian-cloud/debian-11"
    }
  }

  network_interface {
    network = "default"
    
    access_config {
      # ఇక్కడ పైన క్రియేట్ చేసిన Static IP ని మన సర్వర్‌కి అటాచ్ చేస్తున్నాం
      nat_ip = google_compute_address.static_ip.address
    }
  }

  tags = ["http-server"]

  labels = {
    environment = "dev"
    team        = "telugu-tech"
  }

  # స్టార్టప్ స్క్రిప్ట్
  metadata_startup_script = <<-EOF
    #!/bin/bash
    apt-get update
    apt-get install -y apache2
    echo "<h1>నమస్కారం! ఇది Static IP తో రన్ అవుతున్న నా GCP వెబ్ సర్వర్.</h1>" > /var/www/html/index.html
    systemctl restart apache2
  EOF
}

# 3. ఫైర్‌వాల్ రూల్ (Port 80 ని ఓపెన్ చేయడానికి)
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

# --- కొత్త మార్పు 2: అవుట్‌పుట్ బ్లాక్ ---
# టెర్మినల్ లో IP అడ్రస్ ప్రింట్ అవ్వడానికి
output "web_server_public_ip" {
  description = "మీ వెబ్ సర్వర్ యొక్క పబ్లిక్ IP ఇక్కడ కాపీ చేసుకోండి:"
  value       = google_compute_address.static_ip.address
}