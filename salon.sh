#! /bin/bash

PSQL="psql --username=freecodecamp --dbname=salon --tuples-only -c"

echo -e "\n~~~~~ MY SALON ~~~~~\n"

echo -e "Welcome to My Salon, how can I help you?\n"

MAIN_MENU(){
  if [[ $1 ]]
  then 
  echo -e "\n$1"
  fi

  # Obtener y mostrar servicios
  SERVICES=$($PSQL "SELECT service_id, name FROM services ORDER BY service_id")
  echo "$SERVICES" | while read SERVICE_ID BAR NAME
  do
    echo "$SERVICE_ID) $NAME"
  done
  
  # Lee la selección del usuario
  read SERVICE_ID_SELECTED

  SERVICE_NAME=$(echo $($PSQL "SELECT name FROM services WHERE service_id = '$SERVICE_ID_SELECTED'"))

  # Si no existe el servicio
  if [[ -z $SERVICE_NAME ]]
  then
    # Se vuelve a llamar al menu principal con el siguiente mensaje
    MAIN_MENU "I could not find that service. What would you like today?"
  else
    # Se piden los datos al usuario
    echo -e "\nWhat's your phone number?\n"
    read CUSTOMER_PHONE

    # Busca el nombre del cliente 
    CUSTOMER_NAME=$(echo $($PSQL "SELECT name FROM customers WHERE phone = '$CUSTOMER_PHONE'"))

    # Si el cliente no existe 
    if [[ -z $CUSTOMER_NAME ]]
    then
      # Pide el nombre del cliente
      echo -e "\nI don't have a record for that phone number, what's your name?"
      read CUSTOMER_NAME

      # Inserta nombre del cliente 
      INSERT_CUSTOMER_RESULT=$($PSQL "INSERT INTO customers(name, phone) VALUES ('$CUSTOMER_NAME', '$CUSTOMER_PHONE')")
    fi

    # Obtiene la hora a la que el usuario quiere el servicio
    echo -e "\nWhat time would you like your $SERVICE_NAME, $CUSTOMER_NAME?\n"
    read SERVICE_TIME

    # Obtinene el id del usuario para añadir la cita
    CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone = '$CUSTOMER_PHONE'")

    # Inserta todos los datos necesario para la cita
    INSERT_APPOINTMENT_RESULT=$($PSQL "INSERT INTO appointments(customer_id, service_id, time) VALUES ('$CUSTOMER_ID', '$SERVICE_ID_SELECTED', '$SERVICE_TIME')")

    echo -e "\nI have put you down for a $SERVICE_NAME at $SERVICE_TIME, $CUSTOMER_NAME.\n"
  fi
}

MAIN_MENU