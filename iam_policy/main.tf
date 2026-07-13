resource "google_project_iam_member" "instance_admin" {
  project = "second-project-500813"
  role    = "roles/compute.instanceAdmin"
  member  = "serviceAccount:svc-one@second-project-500813.iam.gserviceaccount.com"
}