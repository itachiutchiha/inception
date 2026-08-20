COMPOSE_FILE = srcs/docker-compose.yml
VOLUMES_PATH = $(HOME)/data

all : up

up : 
	mkdir -p $(VOLUMES_PATH)/db
	mkdir -p $(VOLUMES_PATH)/wp
	docker compose -f $(COMPOSE_FILE) up --build -d
    
down :
	docker compose -f $(COMPOSE_FILE) down

clean :
	docker compose -f $(COMPOSE_FILE) down --volumes

fclean : clean
	docker compose -f $(COMPOSE_FILE) down --rmi all
	sudo rm -rf $(VOLUMES_PATH)

re : fclean all
