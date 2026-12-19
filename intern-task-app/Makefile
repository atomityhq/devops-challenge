
all: b
	kind create cluster --name intern-task
	kind load docker-image intern-task-app:local --name intern-task
	kubectl apply -f k8s/
	kubectl rollout status deployment/intern-task-app --timeout=60s

b:
	docker build -t intern-task-app:local .

t:
	kubectl port-forward svc/intern-task-app 8080:80 &

tt: 
	@curl localhost:8080;
	@curl localhost:8080/healthz;

ap:
	kubectl apply -f k8s/

fclean:
	kind delete clusters intern-task

re: fclean all

ret: fclean all t

d:
	docker rm -f app
	docker run -p 8123:8080 -e PORT=8080 --name app intern-task-app:local
ds: b
	docker rm -f app
	docker run -p 8123:8080 --name app intern-task-app:local

dd:
	@curl localhost:8123;
	@curl localhost:8123/healthz; 
	

.PHONY: all a ap b fclean re t tt d dd ds ret


