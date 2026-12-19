pipeline {
    agent any

    environment {
        AWS_REGION            = 'us-east-1'
        IMAGE_NAME            = 'orders-service'
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Test') {
    steps {
        sh '''
           python3 -m venv .venv && . .venv/bin/activate
           
            pip install --upgrade pip
            pip install -r app/requirements-dev.txt

            echo "Running Flake8..."
            flake8 app/

            echo "Running Pytest..."
            pytest
        '''
    }
}

        stage('Build') {
            steps {
                sh 'docker build -t ${IMAGE_NAME}:${GIT_COMMIT} .'
            }
        }

        stage('Push') {
            steps {
                echo 'TODO: log in to ECR and push the image'
            }
        }
    }
}
