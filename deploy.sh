#!/bin/bash
# Quick deploy script for local testing
# Usage: ./deploy.sh [frontend|backend|all]

set -e

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

deploy_frontend() {
    echo "🔨 Building frontend..."
    cd "$PROJECT_ROOT/frontend"
    npm run build
    echo "✅ Frontend built to dist/"
}

deploy_backend() {
    echo "🔨 Building backend Docker image..."
    cd "$PROJECT_ROOT/backend"
    docker build -t yrzabota-pb .
    echo "✅ Backend image built: yrzabota-pb"
}

deploy_all() {
    deploy_frontend
    deploy_backend
    echo ""
    echo "🚀 To run locally:"
    echo "  Frontend: cd frontend && npm run preview"
    echo "  Backend:  docker run -p 8090:8090 -v \$(pwd)/backend/pb_data:/pb_data yrzabota-pb"
}

case "${1:-all}" in
    frontend)
        deploy_frontend
        ;;
    backend)
        deploy_backend
        ;;
    all)
        deploy_all
        ;;
    *)
        echo "Usage: $0 [frontend|backend|all]"
        exit 1
        ;;
esac