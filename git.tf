# 1. Provider బ్లాక్ (GCP సెట్టింగ్స్)
provider "google" {
  project = "your-gcp-project-id" # మీ ప్రాజెక్ట్ ID ఖచ్చితంగా ఇవ్వాలి
  region  = "us-central1"
  zone    = "us-central1-a"
}

# 2. VM ఇన్స్టెన్స్ క్రియేషన్
resource "google_compute_instance" "my_advanced_vm" {
  name         = "my-telugu-web-server" # కొత్త పేరు
  machine_type = "e2-micro"

  boot_disk {
    initialize_params {
      image = "debian-cloud/debian-11"
    }
  }

  network_interface {
    network = "default"
    access_config {
      # పబ్లిక్ IP ఆటోమేటిక్ గా వస్తుంది
    }
  }

  # --- కొత్తగా యాడ్ చేసినవి (NEW ADDITIONS) ---

  # 1. Tags (ఫైర్‌వాల్ రూల్ కనెక్ట్ చేయడానికి)
  tags = ["http-server"]

  # 2. Labels (గుర్తింపు కోసం)
  labels = {
    environment = "dev"
    team        = "telugu-tech"
  }

  # 3. Startup Script (సర్వర్ స్టార్ట్ అవ్వగానే Apache ఇన్స్టాల్ అయ్యి వెబ్ పేజీ క్రియేట్ అవుతుంది)
  metadata_startup_script = <<-EOF
    #!/bin/bash
    apt-get update
    apt-get install -y apache2
    echo "<h1>నమస్కారం! ఇది Terraform ద్వారా క్రియేట్ చేసిన నా కొత్త GCP వెబ్ సర్వర్.</h1>" > /var/www/html/index.html
    systemctl restart apache2
  EOF
}

# 3. ఫైర్‌వాల్ రూల్ క్రియేషన్ (కొత్తగా యాడ్ చేసిన రిసోర్స్)
resource "google_compute_firewall" "allow_http" {
  name    = "allow-http-traffic"
  network = "default"

  # HTTP ట్రాఫిక్ (Port 80) ని అలో చేయడం
  allow {
    protocol = "tcp"
    ports    = ["80"]
  }

  # ఎవరైనా ఇంటర్నెట్ నుండి చూడొచ్చు
  source_ranges = ["0.0.0.0/0"]
  
  # ఈ రూల్ పైన ఉన్న "http-server" ట్యాగ్ ఉన్న VM కి మాత్రమే అప్లై అవుతుంది
  target_tags   = ["http-server"]
}