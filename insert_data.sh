#! /bin/bash

if [[ $1 == "test" ]]
then
  PSQL="psql --username=postgres --dbname=worldcuptest -t --no-align -c"
else
  PSQL="psql --username=freecodecamp --dbname=worldcup -t --no-align -c"
fi

# Kosongkan tabel supaya bisa di-run berkali-kali tanpa duplikat
echo $($PSQL "TRUNCATE TABLE games, teams;")

# Baca CSV
cat games.csv | while IFS=',' read YEAR ROUND WINNER OPPONENT WINNER_GOALS OPPONENT_GOALS
do
  # Skip header
  if [[ $YEAR != "year" ]]
  then
    # Masukkan tim pemenang ke tabel teams jika belum ada
    TEAM_ID=$($PSQL "SELECT team_id FROM teams WHERE name='$WINNER';")
    if [[ -z $TEAM_ID ]]
    then
      $PSQL "INSERT INTO teams(name) VALUES('$WINNER');"
      TEAM_ID=$($PSQL "SELECT team_id FROM teams WHERE name='$WINNER';")
    fi

    # Masukkan tim lawan ke tabel teams jika belum ada
    TEAM_ID_OPP=$($PSQL "SELECT team_id FROM teams WHERE name='$OPPONENT';")
    if [[ -z $TEAM_ID_OPP ]]
    then
      $PSQL "INSERT INTO teams(name) VALUES('$OPPONENT');"
      TEAM_ID_OPP=$($PSQL "SELECT team_id FROM teams WHERE name='$OPPONENT';")
    fi

    # Masukkan data game ke tabel games
    $PSQL "INSERT INTO games(year, round, winner_id, opponent_id, winner_goals, opponent_goals)
           VALUES($YEAR, '$ROUND', $TEAM_ID, $TEAM_ID_OPP, $WINNER_GOALS, $OPPONENT_GOALS);"
  fi
done
