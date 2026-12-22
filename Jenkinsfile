pipeline {
    agent any

    environment {
        AWS_ACCOUNT_ID="194493795008"
        IMAGE_REPO_NAME="orders-service-app"
        EC2_INSTANCE_ID = 'i-08e2b40930a913999'
        AWS_REGION      = 'us-east-1'
        APP_PORT = '5000'
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Test') {
            when {
                anyOf {
                    changeset "app/**"
                    changeset "tests/**"
                    changeset "Dockerfile"
                    changeset "Jenkinsfile"

                }
            }

    steps {
        sh '''
            python3 -m venv .venv && . .venv/bin/activate

            pip install -r app/requirements.txt -r app/requirements-dev.txt

            echo "Running Flake8..."
            flake8 app/

            echo "Running Pytest..."
            pytest
        '''
    }
}

        stage('Build') {
            when {
                anyOf {
                    changeset "app/**"
                    changeset "tests/**"
                    changeset "Dockerfile"
                    changeset "Jenkinsfile"

                }
            }

            steps {
                sh "docker build -t ${IMAGE_REPO_NAME}:${GIT_COMMIT} ."
            }
        }

        stage('Push') {
            
                when {
                anyOf {
                    changeset "app/**"
                    changeset "tests/**"
                    changeset "Dockerfile"
                    changeset "Jenkinsfile"

                }
            
            }
            steps {

                withCredentials([[$class: 'AmazonWebServicesCredentialsBinding', credentialsId: 'ecr-repo-access']])
                { 
                    sh 'aws sts get-caller-identity'

                echo "Logging into AWS ECR"
                sh "aws ecr get-login-password --region ${AWS_REGION} | docker login --username AWS --password-stdin ${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com"
                
                echo "Tagging the image"

                sh "docker tag ${IMAGE_REPO_NAME}:${GIT_COMMIT} ${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com/${IMAGE_REPO_NAME}:${GIT_COMMIT}"

                echo "Pushing Image to the ECR Repository"

                 sh "docker push ${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com/${IMAGE_REPO_NAME}:${GIT_COMMIT}"
            }}
        }

        stage('Deploy'){
                when {
                anyOf {
                    changeset "app/**"
                    changeset "tests/**"
                    changeset "Dockerfile"
                    changeset "Jenkinsfile"

                }
            }

            steps {

                withCredentials([[$class: 'AmazonWebServicesCredentialsBinding', credentialsId: 'ecr-repo-access']])
                { 
               
               sh '''
                aws ssm send-command \
                  --instance-ids "${EC2_INSTANCE_ID}" \
                  --region "${AWS_REGION}" \
                  --document-name "AWS-RunShellScript" \
                  --parameters 'commands=[
                    "aws ecr get-login-password --region '"${AWS_REGION}"' | docker login --username AWS --password-stdin '"${AWS_ACCOUNT_ID}".dkr.ecr."${AWS_REGION}".amazonaws.com'",
                    "docker pull '"${AWS_ACCOUNT_ID}"'.dkr.ecr.'"${AWS_REGION}"'.amazonaws.com/'"${IMAGE_REPO_NAME}"':'"${GIT_COMMIT}"'",
                    "docker stop '"${IMAGE_REPO_NAME}"' || true",
                    "docker rm -f '"${IMAGE_REPO_NAME}"' || true",
                    "docker run -d --name '"${IMAGE_REPO_NAME}"' --restart unless-stopped -p '"${APP_PORT}"':'"${APP_PORT}"' '"${AWS_ACCOUNT_ID}"'.dkr.ecr.'"${AWS_REGION}"'.amazonaws.com/'"${IMAGE_REPO_NAME}"':'"${GIT_COMMIT}"'"
                    "docker run -d --name '"${IMAGE_REPO_NAME}"' --restart unless-stopped --log-driver=awslogs --log-opt awslogs-region='"${AWS_REGION}"' --log-opt awslogs-group='/devops/orders-app' -p '"${APP_PORT}"':'"${APP_PORT}"' '"${AWS_ACCOUNT_ID}"'.dkr.ecr.'"${AWS_REGION}"'.amazonaws.com/'"${IMAGE_REPO_NAME}"':'"${GIT_COMMIT}"'"
                 
                  ]'

                 
            '''
                         
            }}

    }
    }
    }