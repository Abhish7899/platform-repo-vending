locals {
  repos = yamldecode(file("${path.module}/repos.yaml")).repos
}

resource "github_repository" "vended" {
  for_each           = local.repos
  name               = each.key
  description        = each.value.description
  visibility         = each.value.visibility
  archive_on_destroy = true

  template {
    owner      = "Abhish7899"
    repository = each.value.template_repo
  }
}
