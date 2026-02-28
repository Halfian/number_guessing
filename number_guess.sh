#!/bin/bash
PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -q -c"
echo "Enter your username:"
read USERNAME

# look up the user
USER_DATA=$($PSQL "SELECT username,games_played,best_game FROM users WHERE username='$USERNAME'")

if [[ -z $USER_DATA ]]
then
  echo "Welcome, $USERNAME! It looks like this is your first time here."
  # insert an initial row
  $PSQL "INSERT INTO users(username) VALUES('$USERNAME')" >/dev/null
  GAMES_PLAYED=0
  BEST_GAME=
else
  EXIST_USERNAME=$(echo $USER_DATA | cut -d'|' -f1)
  GAMES_PLAYED=$(echo $USER_DATA | cut -d'|' -f2)
  BEST_GAME=$(echo $USER_DATA | cut -d'|' -f3)
  echo "Welcome back, $EXIST_USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
fi

# generate a secret number
RANDOM_NUMBER=$(( RANDOM % 1000 + 1 ))
NUMBER_OF_GUESSES=0

echo "Guess the secret number between 1 and 1000:"
while true
do
  read GUESS
  # validate input
  if ! [[ $GUESS =~ ^[0-9]+$ ]]
  then
    echo "That is not an integer, guess again:"
    continue
  fi
  ((NUMBER_OF_GUESSES++))
  if [[ $GUESS -gt $RANDOM_NUMBER ]]
  then
    echo "It's lower than that, guess again:"
  elif [[ $GUESS -lt $RANDOM_NUMBER ]]
  then
    echo "It's higher than that, guess again:"
  else
    echo "You guessed it in $NUMBER_OF_GUESSES tries. The secret number was $RANDOM_NUMBER. Nice job!"
    break
  fi
done

# update stats
if [[ -z $USER_DATA ]]
then
  # first game
  $PSQL "UPDATE users SET games_played=1, best_game=$NUMBER_OF_GUESSES WHERE username='$USERNAME'" >/dev/null
else
  NEW_GAMES_PLAYED=$((GAMES_PLAYED + 1))
  if [[ -z $BEST_GAME ]] || [[ $NUMBER_OF_GUESSES -lt $BEST_GAME ]]
  then
    $PSQL "UPDATE users SET games_played=$NEW_GAMES_PLAYED, best_game=$NUMBER_OF_GUESSES WHERE username='$USERNAME'" >/dev/null
  else
    $PSQL "UPDATE users SET games_played=$NEW_GAMES_PLAYED WHERE username='$USERNAME'" >/dev/null
  fi
fi