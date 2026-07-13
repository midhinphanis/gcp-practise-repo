#vpc creation

resource "google_compute_network" "custom_network" {
  name = "custom-nw"
  auto_create_subnetworks = false
}

#subnets creation

resource "google_compute_subnetwork" "custom_subnet_a" {
    name = "subnet-a"
    network = google_compute_network.custom_network.id
    ip_cidr_range = "10.0.1.0/24"
    region = "us-central1"

    depends_on = [ google_compute_network.custom_network ]
}

resource "google_compute_subnetwork" "custom_subnet_b" {
    name = "subnet-b"
    network = google_compute_network.custom_network.id
    ip_cidr_range = "10.0.2.0/24"
    region = "us-east4"

    depends_on = [ google_compute_network.custom_network]
}
#gce creation

resource "google_compute_instance" "instances" {
    count = 3
    name = "instance-${count.index}"
    zone = var.zoone[count.index]
    machine_type = "e2-medium"
    boot_disk {
    initialize_params {
      image = "debian-cloud/debian-12"
    }
  }
  network_interface {
    subnetwork = google_compute_subnetwork.custom_subnet_a.id

    access_config {
      
    }
  }
  
}

resource "google_compute_instance" "vm" {
    count = 2
    name = "vm-${count.index}"
    zone = var.zone[count.index]
    machine_type = "e2-medium"
    boot_disk {
    initialize_params {
      image = "debian-cloud/debian-12"
    }
  }
  network_interface {
    subnetwork = google_compute_subnetwork.custom_subnet_b.id

    access_config {
      
    }
  }
  tags = ["deny-ping"]
}

#firewall
resource "google_compute_firewall" "allow_ssh" {
    name = "allow-ssh"
    network = google_compute_network.custom_network.id

    allow {
        protocol = "tcp"
      ports = [22]
    }

    source_ranges = [ "0.0.0.0/0" ]
    

    depends_on = [ google_compute_network.custom_network ]
}

resource "google_compute_firewall" "ping" {
    name = "allow-ping"
    network = google_compute_network.custom_network.id

    allow {
      protocol = "icmp"
    }

    source_ranges = [
        "10.0.1.0/24",
        "10.0.2.0/24"
    ]
    
}

resource "google_compute_firewall" "pong" {
    name = "deny-ping"
    network = google_compute_network.custom_network.id

    priority = 900
    
    deny {
      protocol = "icmp"
    }

    source_ranges = ["10.0.1.4/32"]
    target_tags = ["deny-ping"]
    
}