pipeline {
    agent none

    options {
        disableConcurrentBuilds()
        timestamps()
        timeout(time: 30, unit: 'MINUTES')
    }

    stages {
        stage('Init, Validate & Plan') {
            agent any
            steps {
                dir('live/prod/repo-vending') {
                    withCredentials([string(credentialsId: 'github-vending-token', variable: 'GITHUB_TOKEN')]) {
                        sh '''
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
                dir('live/prod/repo-vending') {
                    unstash 'tfplan-repo-vending'
                    withCredentials([string(credentialsId: 'github-vending-token', variable: 'GITHUB_TOKEN')]) {
                        sh '''
                            set -euo pipefail
                            terraform init -input=false
                            terraform apply -input=false tfplan
                        '''
                    }
                }
            }
        }
    }
}
