#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=periodic_table -t --no-align -c"

MAIN_PROGRAM() {
  if [[ -z $1 ]]
  then
    echo Please provide an element as an argument.
  else
    PRINT_ELEMENT $1
  fi

}



PRINT_ELEMENT() {
  INPUT=$1 
  
  if [[ ! $INPUT =~ ^[0-9]+$ ]]
  then
    ATOMIC_NUMBER=$(echo $($PSQL "select atomic_number from elements where name = '$INPUT' or symbol = '$INPUT';") | sed 's/ //g')
  else
    ATOMIC_NUMBER=$(echo $($PSQL "select atomic_number from elements where atomic_number=$INPUT;") | sed 's/ //g')
  fi

  if [[ -z $ATOMIC_NUMBER ]]
  then
    echo I could not find that element in the database.
  else
    SYMBOL=$(echo $($PSQL "select symbol from elements where atomic_number = $ATOMIC_NUMBER;")| sed 's/ //g')
    NAME=$(echo $($PSQL "select name from elements where atomic_number = $ATOMIC_NUMBER;")| sed 's/ //g')
    ATOMIC_MASS=$(echo $($PSQL "select atomic_mass from properties where atomic_number = $ATOMIC_NUMBER;")| sed 's/ //g')
    MELTING_POINT_CELSIUS=$(echo $($PSQL "select melting_point_celsius from properties where atomic_number = $ATOMIC_NUMBER;")| sed 's/ //g')
    BOILING_POINT_CELSIUS=$(echo $($PSQL "select boiling_point_celsius from properties where atomic_number = $ATOMIC_NUMBER;")| sed 's/ //g')
    TYPE_ID=$(echo $($PSQL "select type_id from properties where atomic_number = $ATOMIC_NUMBER;") | sed 's/ //g')
    TYPE=$(echo $($PSQL "select types.type from elements left join properties using(atomic_number) left join types using(type_id) where atomic_number = $ATOMIC_NUMBER;") | sed 's/ //g')

    echo "The element with atomic number $ATOMIC_NUMBER is $NAME ($SYMBOL). It's a $TYPE, with a mass of $ATOMIC_MASS amu. $NAME has a melting point of $MELTING_POINT_CELSIUS celsius and a boiling point of $BOILING_POINT_CELSIUS celsius."

  fi
}

MAIN_PROGRAM $1