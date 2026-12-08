
pipeline {
    agent any

    parameters {
        booleanParam(
            name: 'DEPLOY_TO_EKS',
            defaultValue: false,
            description: 'Deploy the application to the EKS dev environment'
        )

        string(
            name: 'EKS_CLUSTER_NAME',
            defaultValue: '',
            description: 'Enter the EKS cluster name when deployment is enabled'
        )
    }

    options {
        timestamps()
        disableConcurrentBuilds()
        timeout(time: 30, unit: 'MINUTES')
        buildDiscarder(logRotator(
            numToKeepStr: '10',
            artifactNumToKeepStr: '5'
        ))
    }

    environment {
        AWS_REGION = 'ap-south-1'
        AWS_ACCOUNT_ID = '968267516716'

        BACKEND_REPO = 'mern-backend'
        FRONTEND_REPO = 'mern-frontend'

        ECR_REGISTRY = "${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com"
    }

    stages {

        stage('Checkout') {
            steps {
                checkout scm

                script {
                    env.IMAGE_TAG = """d${sh(
                        script: 'git rev-parse --short=12 HEAD',
                        returnStdout: true
                    ).trim()}-${env.BUILD_NUMBER}"""

                    echo "Git branch: ${env.BRANCH_NAME ?: 'dev'}"
                    echo "Image tag: ${env.IMAGE_TAG}"
                }
            }
        }

        // stage('Backend Tests') {
        //     steps {
        //         dir('backend') {
        //             sh '''
        //                 echo "Installing backend dependencies..."
        //                 npm i
        //
        //                 echo "Running backend tests..."
        //                 npm test
        //             '''
        //         }
        //     }
        // }

        stage('Frontend Tests and Build') {
            steps {
                dir('frontend') {
                    sh '''
                        set -e

                        echo "Installing frontend dependencies..."
                        npm ci

                        echo "Running frontend lint..."
                        npm run lint

                        echo "Running frontend tests..."
                        npm test

                        echo "Building React application..."
                        npm run build
                    '''
                }
            }
        }

        stage('Docker Build') {
            steps {
                sh '''
                    set -e

                    echo "Building backend image..."

                    docker build \
                      -f backend/Dockerfile \
                      -t ${ECR_REGISTRY}/${BACKEND_REPO}:${IMAGE_TAG} \
                      backend

                    echo "Building frontend image..."

                    docker build \
                      -f frontend/Dockerfile \
                      -t ${ECR_REGISTRY}/${FRONTEND_REPO}:${IMAGE_TAG} \
                      frontend

                    echo "Docker images built successfully."
                '''
            }
        }

        stage('AWS Authentication') {
            steps {
                sh '''
                    set -e

                    echo "Checking AWS identity..."
                    aws sts get-caller-identity

                    echo "Logging in to Amazon ECR..."

                    aws ecr get-login-password \
                      --region ${AWS_REGION} \
                    | docker login \
                      --username AWS \
                      --password-stdin ${ECR_REGISTRY}
                '''
            }
        }

        stage('Push Images to ECR') {
            steps {
                sh '''
                    set -e

                    echo "Pushing backend image..."

                    docker push \
                      ${ECR_REGISTRY}/${BACKEND_REPO}:${IMAGE_TAG}

                    echo "Pushing frontend image..."

                    docker push \
                      ${ECR_REGISTRY}/${FRONTEND_REPO}:${IMAGE_TAG}

                    echo "Both images pushed successfully."
                '''
            }
        }

        stage('Verify ECR Images') {
            steps {
                sh '''
                    set -e

                    echo "Verifying backend image..."

                    aws ecr describe-images \
                      --repository-name ${BACKEND_REPO} \
                      --image-ids imageTag=${IMAGE_TAG} \
                      --region ${AWS_REGION}

                    echo "Verifying frontend image..."

                    aws ecr describe-images \
                      --repository-name ${FRONTEND_REPO} \
                      --image-ids imageTag=${IMAGE_TAG} \
                      --region ${AWS_REGION}

                    echo "ECR image verification successful."
                '''
            }
        }

        stage('Deploy to EKS - DEV') {
            when {
                expression {
                    return params.DEPLOY_TO_EKS == true
                }
            }

            steps {
                script {
                    if (!params.EKS_CLUSTER_NAME?.trim()) {
                        error('EKS_CLUSTER_NAME is required when DEPLOY_TO_EKS is enabled.')
                    }

                    if (env.BRANCH_NAME != 'dev') {
                        error('This deployment stage currently supports only the dev branch.')
                    }
                }

                sh '''
                    set -e

                    echo "Checking Kubernetes tools..."

                    command -v kubectl

                    echo "Updating kubeconfig..."

                    aws eks update-kubeconfig \
                      --region ${AWS_REGION} \
                      --name "${EKS_CLUSTER_NAME}"

                    echo "Checking cluster connectivity..."

                    kubectl cluster-info

                    echo "Creating dev namespace..."

                    kubectl create namespace mern-dev \
                      --dry-run=client -o yaml | kubectl apply -f -

                    echo "Applying External Secrets configuration..."

                    kubectl apply -k k8s/overlays/dev-secrets

                    echo "Waiting for ExternalSecret synchronization..."

                    kubectl wait \
                      --namespace mern-dev \
                      --for=condition=Ready \
                      externalsecret/mern-app-secrets \
                      --timeout=180s

                    echo "Running database migration..."

                    kubectl delete job mern-db-migration \
                      --namespace mern-dev \
                      --ignore-not-found \
                      --wait=true

                    kubectl kustomize k8s/overlays/dev-migration \
                      | sed \
                        -e "s|image: ${ECR_REGISTRY}/${BACKEND_REPO}$|image: ${ECR_REGISTRY}/${BACKEND_REPO}:${IMAGE_TAG}|" \
                      | kubectl apply -f -

                    kubectl wait \
                      --namespace mern-dev \
                      --for=condition=complete \
                      job/mern-db-migration \
                      --timeout=600s

                    echo "Applying application manifests with immutable image tags..."

                    kubectl kustomize k8s/overlays/dev \
                      | sed \
                        -e "s|image: ${ECR_REGISTRY}/${BACKEND_REPO}$|image: ${ECR_REGISTRY}/${BACKEND_REPO}:${IMAGE_TAG}|" \
                        -e "s|image: ${ECR_REGISTRY}/${FRONTEND_REPO}$|image: ${ECR_REGISTRY}/${FRONTEND_REPO}:${IMAGE_TAG}|" \
                      | kubectl apply -f -

                    echo "Waiting for backend rollout..."

                    kubectl rollout status \
                      deployment/mern-backend \
                      --namespace mern-dev \
                      --timeout=300s

                    echo "Waiting for frontend rollout..."

                    kubectl rollout status \
                      deployment/mern-frontend \
                      --namespace mern-dev \
                      --timeout=300s

                    echo "Deployment completed."

                    kubectl get deployments,pods,services \
                      --namespace mern-dev
                '''
            }
        }
    }

    post {
        success {
            echo 'SUCCESS: CI pipeline completed successfully.'
            echo 'Backend and frontend images are available in ECR.'
        }

        failure {
            echo 'FAILED: Check Jenkins Console Output for details.'
        }

        always {
            echo 'Pipeline execution completed.'
        }
    }
}
