#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -q -c"

# Use quiet output mode so only game messages are printed.
echo -n "Enter your username:"
read -r USERNAME

USER_DATA=$($PSQL "SELECT games_played,best_game FROM users WHERE username='$USERNAME'")

if [[ -z $USER_DATA ]]; then
  echo "Welcome, $USERNAME! It looks like this is your first time here."
  $PSQL "INSERT INTO users(username,games_played,best_game) VALUES('$USERNAME',0,1000000)"
  GAMES_PLAYED=0
  BEST_GAME=1000000
else
  GAMES_PLAYED=$(echo "$USER_DATA" | cut -d'|' -f1)
  BEST_GAME=$(echo "$USER_DATA" | cut -d'|' -f2)
  echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
fi

update_user_stats() {
  if [[ $GAMES_PLAYED == 0 ]]; then
    GAMES_PLAYED=1
    BEST_GAME=$NUMBER_OF_GUESSES
  else
    GAMES_PLAYED=$((GAMES_PLAYED + 1))
    if (( NUMBER_OF_GUESSES < BEST_GAME )); then
      BEST_GAME=$NUMBER_OF_GUESSES
    fi
  fi

  $PSQL "UPDATE users SET games_played=$GAMES_PLAYED, best_game=$BEST_GAME WHERE username='$USERNAME'"
}

SECRET_NUMBER=$(( RANDOM % 1000 + 1 ))
NUMBER_OF_GUESSES=0

echo "Guess the secret number between 1 and 1000:"
while read -r GUESS; do
  if [[ ! $GUESS =~ ^[0-9]+$ ]]; then
    echo "That is not an integer, guess again:"
    continue
  fi

  NUMBER_OF_GUESSES=$((NUMBER_OF_GUESSES + 1))

  if (( GUESS < SECRET_NUMBER )); then
    echo "It's higher than that, guess again:"
  elif (( GUESS > SECRET_NUMBER )); then
    echo "It's lower than that, guess again:"
  else
    break
  fi

done

update_user_stats

echo "You guessed it in $NUMBER_OF_GUESSES tries. The secret number was $SECRET_NUMBER. Nice job!"
