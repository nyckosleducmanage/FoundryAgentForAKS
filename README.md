# FoundryAgentForAKS

Deploy Microsoft Foundry hosted agents on an AKS cluster you own (*hosted agents on your own AKS*, preview), entirely with Terraform and driven by GitHub Actions.

![Architecture](docs/images/architecture.png)

## Architecture

```
GitHub Actions (OIDC, no secrets)
  |
  +-- infra/   AKS (Kata pool), ACR, Foundry + project + model, identities, App Insights
  +-- src/     agent image (Agent Framework, Responses protocol)
  +-- agents/  Foundry agents (azapi_data_plane_resource Microsoft.Foundry/agents@v1)

Client --> Foundry Agent Service --> foundry-router (AKS) --> agent pod (Kata) --> model
```

## Screenshots

The Foundry account is attached to the AKS cluster at creation time (*Agent hosting* section):

![Agent hosting on a connected AKS cluster](docs/images/portal-agent-hosting.png)

The two hosted agents of the project, then a question asked to `architecte-azure` in the playground, with the log stream of its session:

![Hosted agents of the project](docs/images/agents-list.png)

![architecte-azure agent playground](docs/images/playground.png)

On the cluster side, the extension deploys its components in `foundry-system`, and each session runs in its own Kata-isolated `sbx-` pod:

![AKS cluster pods](docs/images/aks-pods.png)

![Session logs in its sandbox pod](docs/images/sandbox-logs.png)

Everything is deployed by GitHub Actions, from the infrastructure to the agents:

![GitHub Actions run](docs/images/github-run.png)

The draw.io source of the architecture diagram is in [docs/images/architecture.drawio](docs/images/architecture.drawio).

## Repository layout

| Folder | Purpose | Terraform state |
| --- | --- | --- |
| `bootstrap/` | State storage account, GitHub identity and federated credentials, roles | Local, run once |
| `infra/` | All the infrastructure | `infra.tfstate` |
| `agents/` | The hosted agents | `agents.tfstate` |
| `src/agent/` | Agent code and Dockerfile | |

## Getting started

1. Bootstrap, with an Owner account on the subscription:

   ```bash
   cd bootstrap
   terraform init
   terraform apply -var subscription_id=<subscription-id>
   ```

   Set `github_oidc_subject_prefix` to match your repository (`gh api repos/<owner>/<repo>/actions/oidc/customization/sub`).

2. In the GitHub repository, create from the bootstrap outputs:
   - secrets `AZURE_CLIENT_ID`, `AZURE_TENANT_ID`, `AZURE_SUBSCRIPTION_ID`;
   - variables `TFSTATE_RESOURCE_GROUP`, `TFSTATE_STORAGE_ACCOUNT`.

3. Push to `main`: the `deploy` workflow applies `infra/`, builds and pushes the image, applies `agents/`, waits for each version to be `active`, then invokes the agents. On a pull request, it only runs a `plan`.

4. To remove everything, run the `destroy` workflow and type `destroy`.

## Invoke an agent

```bash
endpoint=$(terraform -chdir=infra output -raw project_endpoint)
token=$(az account get-access-token --resource https://ai.azure.com --query accessToken -o tsv)
curl -s -X POST "$endpoint/agents/architecte-azure/endpoint/protocols/openai/responses?api-version=v1" \
  -H "Authorization: Bearer $token" -H "Content-Type: application/json" \
  -d '{"input":"Which Azure service should host an API?"}'
```

## Limitations

- Preview feature: `agentHostingConfigurations` can only be set when the Foundry account is created and cannot be changed afterwards.
- BYO-AKS only accepts container images, not deployment from source code.
