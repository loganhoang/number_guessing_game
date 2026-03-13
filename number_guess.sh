#!/bin/bash
PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

SECRET_NUMBER=$(( $RANDOM % 1000 + 1 ))

echo "Enter your username:"
read USERNAME

#get user info

USER_ID=$($PSQL "SELECT user_id FROM users WHERE username='$USERNAME'")
#if have user id mean returned user
if [[ -z $USER_ID ]]
then
  # new user
  echo "Welcome, $USERNAME! It looks like this is your first time here."
  INSERT_USER_RESULT=$($PSQL "INSERT INTO users(username) VALUES('$USERNAME')")
  USER_ID=$($PSQL "SELECT user_id FROM users WHERE username='$USERNAME'")

else
  #returned user
  #game played, best game
  GAME_PLAYED=$($PSQL "SELECT COUNT(*) FROM games WHERE user_id=$USER_ID")
  BEST_GAME=$($PSQL "SELECT MIN(guesses) FROM games WHERE user_id=$USER_ID")
  echo "Welcome back, $USERNAME! You have played $GAME_PLAYED games, and your best game took $BEST_GAME guesses."
fi

echo "Guess the secret number between 1 and 1000:"

TRIES=0
while true
do
  read USER_GUESS
  (( TRIES++ ))
  #check if guess interger
  if [[ ! $USER_GUESS =~ ^[0-9]+$ ]]
  then
  #not an interger
    echo "That is not an integer, guess again:"
  elif [[ $USER_GUESS -eq $SECRET_NUMBER ]]
  then
    # if guessed
    INSERT_GAME_RESULT=$($PSQL "INSERT INTO games(user_id, guesses) VALUES($USER_ID, $TRIES)")
    echo "You guessed it in $TRIES tries. The secret number was $SECRET_NUMBER. Nice job!"
    break
    elif [[ $USER_GUESS -gt $SECRET_NUMBER ]]
    then
      #if guess biger secret number
      echo "It's higher than that, guess again:"
    else
      echo "It's lower than that, guess again:"
  fi
done