pipeline {
    agent none

    parameters {
        string(name: 'REPO_NAME', defaultValue: '', description: 'New repository name (leave blank to only sync existing repos.yaml)')
        string(name: 'DESCRIPTION', defaultValue: 'Vended via platform-repo-vending', description: 'Repository description')
        choice(name: 'VISIBILITY', choices: ['public', 'private'], description: 'Repository visibility')
        choice(name: 'TEMPLATE_REPO', choices: ['template-terraform-aws', 'template-microservice-app', 'template-ansible-aws'], description: 'Template repository')
    }

    options {
        disableConcurrentBuilds()
        timestamps()
        timeout(time: 30, unit: 'MINUTES')
    }

    stages {
        stage('Update Catalog') {
            when {
                branch 'main'
                expression { return params.REPO_NAME?.trim() }
            }
            agent any
            steps {
                withCredentials([string(credentialsId: 'github-vending-token', variable: 'GITHUB_TOKEN')]) {
                    sh '''#!/bin/bash
set -euo pipefail

CATALOG="live/prod/repo-vending/repos.yaml"

if grep -qE "^  ${REPO_NAME}:" "$CATALOG"; then
  echo "ERROR: Repository '${REPO_NAME}' already exists in $CATALOG"
  exit 1
fi

cat <<EOF >> "$CATALOG"

  ${REPO_NAME}:
    description: "${DESCRIPTION}"
    visibility: "${VISIBILITY}"
    template_repo: "${TEMPLATE_REPO}"
EOF

git config user.name "jenkins-platform-bot"
git config user.email "jenkins-bot@users.noreply.github.com"
git add "$CATALOG"
git commit -m "feat(catalog): add ${REPO_NAME} via Jenkins"
git push "https://x-access-token:${GITHUB_TOKEN}@github.com/Abhish7899/platform-repo-vending.git" HEAD:main
'''
                }
            }
        }

        stage('Init, Validate & Plan') {
            agent any
            steps {
                script {
                    if (env.BRANCH_NAME == 'main') {
                        sh '''#!/bin/bash
set -euo pipefail
git fetch origin main
git checkout -f origin/main
'''
                    }
                }
                sh '''#!/bin/bash
set -euo pipefail
git rev-parse HEAD > .target-sha
'''
                stash name: 'target-sha', includes: '.target-sha'
                dir('live/prod/repo-vending') {
                    withCredentials([string(credentialsId: 'github-vending-token', variable: 'GITHUB_TOKEN')]) {
                        sh '''#!/bin/bash
set -euo pipefail
terraform fmt -check -recursive
terraform init -input=false
terraform validate
terraform plan -input=false -out=tfplan
'''
                    }
                    stash name: 'tfplan-repo-vending', includes: 'tfplan'
                }
            }
        }

        stage('Approval') {
            when {
                branch 'main'
            }
            steps {
                timeout(time: 15, unit: 'MINUTES') {
                    input message: 'Apply Terraform plan to create/update GitHub repositories?', ok: 'Apply'
                }
            }
        }

        stage('Apply') {
            when {
                branch 'main'
            }
            agent any
            steps {
                unstash 'target-sha'
                sh '''#!/bin/bash
set -euo pipefail
git fetch origin main
git checkout -f "$(cat .target-sha)"
'''
                dir('live/prod/repo-vending') {
                    unstash 'tfplan-repo-vending'
                    withCredentials([string(credentialsId: 'github-vending-token', variable: 'GITHUB_TOKEN')]) {
                        sh '''#!/bin/bash
set -euo pipefail
terraform init -input=false
terraform apply -input=false -parallelism=1 tfplan
'''
                    }
                }
            }
        }
    }
}
