# The project factory input. One entry per app; each app gets a dev and a prod project.
# Nothing here is secret (public repo, ADR 025): GitHub repo IDs are public.
locals {
  apps = {
    # GlitchOps: docs-as-code wiki — Firebase Hosting (custom domains) → Cloud Run login server
    # with Firebase Auth (glitch-ops ADRs; content in a private repo)
    ops = {
      repo_id = "1387711334"
      # Firebase Hosting rewrites need ingress "all"; the login server authenticates every request
      public_ingress = true
      apis = [
        "artifactregistry.googleapis.com",
        "firebase.googleapis.com",
        "firebasehosting.googleapis.com",
        "identitytoolkit.googleapis.com",
        "run.googleapis.com",
      ]
      roles = [
        "roles/artifactregistry.admin",
        "roles/firebase.viewer",
        "roles/firebasehosting.admin",
        "roles/identityplatform.admin",
        "roles/run.admin",
      ]
      # Created here because the deployer can't grant IAM: the wiki server may only mint
      # Firebase session cookies.
      runtime_accounts = {
        wiki-server = ["firebaseauth.users.createSession"]
      }
    }

    # GlitchStruggle: daily struggle bingo — static Firebase Hosting site, no backend
    # (CI uploads files with the Firebase CLI; Terraform owns the site and custom domain)
    struggle = {
      repo_id        = "1475764439"
      public_ingress = false # no Cloud Run
      apis = [
        "firebase.googleapis.com",
        "firebasehosting.googleapis.com",
      ]
      roles = [
        "roles/firebase.viewer",
        "roles/firebasehosting.admin",
      ]
    }

    # GlitchQuiz: family trivia game — static client on Firebase Hosting, game server on Cloud Run
    # (WebSockets straight from browsers, so no Hosting rewrite), room snapshots in GCS
    quiz = {
      repo_id = "1476004074"
      # Browsers open the WebSocket to the run.app URL directly; the app gates room creation itself
      public_ingress = true
      apis = [
        "artifactregistry.googleapis.com",
        "firebase.googleapis.com",
        "firebasehosting.googleapis.com",
        "run.googleapis.com",
        "storage.googleapis.com",
      ]
      roles = [
        "roles/artifactregistry.admin",
        "roles/firebase.viewer",
        "roles/firebasehosting.admin",
        "roles/run.admin",
        "roles/storage.admin", # creates the snapshot bucket (CMEK, lifecycle rule)
      ]
      # The game server reads and writes room snapshots; deployers can't grant that.
      runtime_accounts = {
        quiz-server = [
          "storage.objects.create",
          "storage.objects.delete",
          "storage.objects.get",
          "storage.objects.list",
        ]
      }
    }
  }

  # Pre-LZ projects: budget + metrics scope only, not managed as project resources (ADR 040)
  legacy_projects = {
    glitchhub-dev = "vk-personal-dashboard"
    wedding-prod  = "project-a60d576f-3d59-42e0-b1f"
  }
}
