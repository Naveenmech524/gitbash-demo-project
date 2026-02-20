# 1. మనం GCP వాడుతున్నామని Terraform కి చెప్పడం (Provider Block)
provider "google" {
  project = "your-gcp-project-id" # ఇక్కడ మీ GCP ప్రాజెక్ట్ ID ఇవ్వాలి
  region  = "us-central1"         # సర్వర్ ఉండాల్సిన రీజియన్
  zone    = "us-central1-a"       # సర్వర్ ఉండాల్సిన జోన్
}

# 2. VM ఇన్స్టెన్స్ క్రియేట్ చేయడం (Resource Block)
resource "google_compute_instance" "my_first_vm" {
  name         = "my-telugu-instance" # మీ సర్వర్ (VM) పేరు
  machine_type = "e2-micro"           # తక్కువ ఖర్చుతో ఉండే బేసిక్ మెషీన్ టైప్

  # 3. ఆపరేటింగ్ సిస్టమ్ (OS) సెట్టింగ్స్
  boot_disk {
    initialize_params {
      image = "debian-cloud/debian-11" # ఇక్కడ మనం Debian Linux వాడుతున్నాం
    }
  }

  # 4. నెట్‌వర్క్ మరియు ఇంటర్నెట్ సెట్టింగ్స్
  network_interface {
    network = "default" # GCP లో ఉండే డీఫాల్ట్ నెట్‌వర్క్

    # సర్వర్‌కి బయట నుండి కనెక్ట్ అవ్వడానికి (Public IP ఇస్తుంది)
    access_config {
      // ఇక్కడ ఏమి రాయకపోయినా ఆటోమేటిక్ గా ఒక పబ్లిక్ IP వస్తుంది
    }
  }
}