#! /bin/bash
PSQL="psql -X --username=freecodecamp --dbname=salon --tuples-only -c"


echo -e "\n~~ Welcome to my Salon ~~\n"
echo -e "\nHow can I help you today?"



MAIN_MENU() {



echo -e "\nWhat is your phone number?"
read CUSTOMER_PHONE

HAVE_CUSTOMER=$($PSQL "SELECT phone,name FROM customers WHERE phone='$CUSTOMER_PHONE'")
if [[  -z $HAVE_CUSTOMER  ]]
then
  echo -e "\nI don't have a record for that phone number, what's your name?"
  read CUSTOMER_NAME

  INSERT_CUSTOMER=$($PSQL "INSERT INTO customers(phone, name) VALUES('$CUSTOMER_PHONE', '$CUSTOMER_NAME')")
  SERVICE_NAME=$($PSQL "SELECT name FROM services WHERE service_id=$SERVICE_ID_SELECTED" | sed 's/^ *//')

  FORMATTED_CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE name='$CUSTOMER_NAME'" | sed 's/^ *//')
  CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE name='$CUSTOMER_NAME'")

  echo -e "\nWhat time would you like your $SERVICE_NAME, $FORMATTED_CUSTOMER_NAME?"
  read SERVICE_TIME

  INSERT_APPOINTMENT=$($PSQL "INSERT INTO appointments(customer_id, service_id, time) VALUES($CUSTOMER_ID, $SERVICE_ID_SELECTED, '$SERVICE_TIME')")

  echo -e "\nI have put you down for a $SERVICE_NAME at $SERVICE_TIME, $FORMATTED_CUSTOMER_NAME."

else
  SERVICE_NAME=$($PSQL "SELECT name FROM services WHERE service_id=$SERVICE_ID_SELECTED" | sed 's/^ *//')
  FORMATTED_CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE phone='$CUSTOMER_PHONE'" | sed 's/^ *//')
  CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE name='$FORMATTED_CUSTOMER_NAME'")

  echo -e "\nWhat time would you like your $SERVICE_NAME, $FORMATTED_CUSTOMER_NAME?"
  read SERVICE_TIME

  INSERT_APPOINTMENT=$($PSQL "INSERT INTO appointments(customer_id, service_id, time) VALUES($CUSTOMER_ID, $SERVICE_ID_SELECTED, '$SERVICE_TIME')")

  echo -e "\nI have put you down for a $SERVICE_NAME at $SERVICE_TIME, $FORMATTED_CUSTOMER_NAME."

fi

}


LIST_SERVICES() {

  if [[  $1  ]]
  then
  echo -e "\n$1"
  fi

  SERVICES=$($PSQL "SELECT service_id, name FROM services;")


  echo "$SERVICES" | while read SERVICE_ID BAR NAME
  do
  echo "$SERVICE_ID) $NAME"
  done

  read SERVICE_ID_SELECTED

  if [[  ! $SERVICE_ID_SELECTED =~ ^[0-9]+$  ]]
  then 
    LIST_SERVICES "I could not find that service. What would you like today?"
  else
    SERVICE_AVAILABLITY=$($PSQL "SELECT service_id FROM services WHERE service_id=$SERVICE_ID_SELECTED")
    if [[  -z $SERVICE_AVAILABLITY  ]]
    then
      LIST_SERVICES "I could not find that service. What would you like today?"
    else
      MAIN_MENU
    fi
  fi

}



LIST_SERVICES
