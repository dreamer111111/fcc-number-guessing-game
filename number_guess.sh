#!/bin/bash
PSQL="psql --username=freecodecamp --dbname=number_guessing_game -t --no-align -c"
SECRET_NUMBER=$(( $RANDOM % 1000 + 1 ))

echo "Enter your username:"
read USERNAME

EXISTING_USER=$($PSQL "SELECT username FROM users WHERE username='$USERNAME'")

if [[ -z $EXISTING_USER ]]
then
  INSERT_USER_RESULT=$($PSQL "INSERT INTO users(username) VALUES ('$USERNAME')")
  echo "Welcome, $USERNAME! It looks like this is your first time here."
  USER_ID=$($PSQL "SELECT user_id FROM users WHERE username='$USERNAME'")
else
  #get the user id 
  USER_ID=$($PSQL "SELECT user_id FROM users WHERE username='$USERNAME'")
  #get games played 
  GAMES_PLAYED=$($PSQL "SELECT COUNT(*) FROM games WHERE user_id='$USER_ID'")
  #get best game
  BEST_GAME=$($PSQL "SELECT MIN(number_of_guesses) FROM games WHERE user_id='$USER_ID'")
  #show the welcome message
  echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
fi


GUESS_COUNT=0

GAME_LOOP() {
  read USER_GUESS
  ((GUESS_COUNT++))

  if [[ ! $USER_GUESS =~ ^[0-9]+$ ]]
  then
    echo "That is not an integer, guess again:"
    GAME_LOOP 

  elif [[ $USER_GUESS -eq $SECRET_NUMBER ]]
  then
    echo "You guessed it in $GUESS_COUNT tries. The secret number was $SECRET_NUMBER. Nice job!"
    
    # IMPORTANT: Update your database here!
    # INSERT INTO games(user_id, number_of_guesses) VALUES(...)
    INSERT_NEW_RESULT=$($PSQL "INSERT INTO games(user_id, number_of_guesses) VALUES($USER_ID, $GUESS_COUNT)")
    
    
  elif [[ $USER_GUESS -gt $SECRET_NUMBER ]]
  then
    echo "It's lower than that, guess again:"
    GAME_LOOP

  else
    echo "It's higher than that, guess again:"
    GAME_LOOP
  fi
}

# Start again
echo "Guess the secret number between 1 and 1000:"
GAME_LOOP
