# --- కొత్త మార్పు 1: Variables (Jenkins/CI-CD నుండి వాల్యూస్ పంపడానికి) ---
variable "gcp_project_id" {
  description = "మీ GCP ప్రాజెక్ట్ ID ఇక్కడ ఇవ్వండి"
  type        = string
  default     = "your-gcp-project-id" # దీన్ని మార్చండి
}

variable "region" {
  default = "us-central1"
}

variable "machine_type" {
  default = "e2-medium" # ప్రాసెసింగ్ కోసం కొంచెం పెద్ద VM 
}

# 1. Provider బ్లాక్ (Variables వాడుతూ)
provider "google" {
  project = var.gcp_project_id
  region  = var.region
  zone    = "${var.region}-a"
}

# 2. Static Public IP
resource "google_compute_address" "static_ip" {
  name = "my-python-app-ip"
}

# 3. సర్వీస్ అకౌంట్
resource "google_service_account" "vm_sa" {
  account_id   = "python-vm-sa"
  display_name = "VM Service Account for Python App"
}

# 4. VM ఇన్స్టెన్స్ క్రియేషన్
resource "google_compute_instance" "my_advanced_vm" {
  name         = "my-python-docker-vm"
  machine_type = var.machine_type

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

  /*service_account {
    email  = google_service_account.vm_sa.email
    scopes = ["cloud-platform"]
  }*/

  # --- కొత్త మార్పు 2: Python యాప్ మరియు Docker బిల్డ్ ఆటోమేషన్ ---
  metadata_startup_script = <<-EOF
    #!/bin/bash
    apt-get update
    apt-get install -y docker.io
    systemctl start docker
    systemctl enable docker
    
    # కోడ్ దాచుకోవడానికి ఒక ఫోల్డర్
    mkdir -p /app
    
    # 1. Python కోడ్ (app.py) క్రియేట్ చేయడం
    cat << 'APP_EOF' > /app/app.py
    from http.server import BaseHTTPRequestHandler, HTTPServer
    class SimpleHandler(BaseHTTPRequestHandler):
        def do_GET(self):
            self.send_response(200)
            self.send_header('Content-type', 'text/html; charset=utf-8')
            self.end_headers()
            self.wfile.write(b"<h1>నమస్కారం! ఇది ఆటోమేటిక్ గా Docker లో రన్ అవుతున్న నా Python అప్లికేషన్.</h1>")
    HTTPServer(('0.0.0.0', 80), SimpleHandler).serve_forever()
    APP_EOF
    
    # 2. Dockerfile క్రియేట్ చేయడం
    cat << 'DOCKER_EOF' > /app/Dockerfile
    FROM python:3.9-slim
    WORKDIR /app
    COPY app.py .
    EXPOSE 80
    CMD ["python", "app.py"]
    DOCKER_EOF
    
    # 3. ఇమేజ్ బిల్డ్ చేసి కంటైనర్ రన్ చేయడం
    cd /app
    docker build -t my-python-app .
    docker run -d -p 80:80 --restart=always my-python-app
  EOF
}

# 5. ఫైర్‌వాల్ రూల్ (Port 80