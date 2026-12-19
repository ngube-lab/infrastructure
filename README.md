# infrastructure

Provisions the resource group, Log Analytics, ACR, the apps' managed
identity, the Container Apps environment and the Container Apps (created
with a placeholder image; each service's pipeline owns its image).

- Modules come from the `modules` repo, pinned by tag (`?ref=v1.0.0`).
- The pipeline is `reusable-workflows/terraform.yml@v1`: plan on PR as a
  comment, apply of the saved plan on `main` after approval on `production`.
- Non-secret settings live in `env/prod.tfvars`.
- Outputs `ACR_NAME`, `RESOURCE_GROUP` and `CONTAINER_APP` become the
  service repo's GitHub variables.
