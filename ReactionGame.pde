/*
  Title:    Reaction Time Game
  Members:  [REINHARD V. TAGAB]
  Date:     December 19, 2026
  Purpose:  Helps students test and train their reaction speed, espescially for athletes
            and can be also be used for fun with your friends and peers.
            It shows your last 5 times, your best time and your average.
  How to use:
    1. Click the START button.
    2. Wait while the screen is RED. Do NOT click yet.
    3. When the screen turns GREEN, click as fast as you can.
    4. Click again to play another round.
    Press R at any time to reset your scores.

  AI-use statement:
    I used Claude to generate a starter
    version of this sketch. I then read and tested all of it, and I
    changed some titles and call out names into my own preference, changed the color, timing.]
*/

// Game states (named constants so the code is easy to read)
final int STATE_START = 0;     // waiting on the start screen
final int STATE_WAITING = 1;   // red screen, waiting for a random delay
final int STATE_GO = 2;        // green screen, player must click now
final int STATE_TOO_EARLY = 3; // player clicked during red
final int STATE_RESULT = 4;    // showing the reaction time

// Start button position and size
final int BTN_X = 200;
final int BTN_Y = 220;
final int BTN_W = 200;
final int BTN_H = 60;

int state = STATE_START;   // current game state
int waitStartTime;         // when the red screen began (ms)
int waitDuration;          // random wait before green (ms)
int goTime;                // when the screen turned green (ms)
int lastReaction;          // most recent reaction time (ms)

int[] history = new int[5]; // array storing the last 5 reaction times
int savedCount = 0;         // how many times are stored so far

void setup() {
  size(600, 400);
  textSize(22);
}

void draw() {
  // Choose the background and message depending on the state
  if (state == STATE_START) {
    background(40, 60, 120);
    drawMessage("Pa paspasay og mata nga dula", "Click START, wait for GREEN, then click fast!");
    drawStartButton();
  } else if (state == STATE_WAITING) {
    background(200, 40, 40);
    drawMessage("Tagda mo Green ha...", "Taymsa wala pa");
    // Turn green once the random delay has passed
    if (millis() - waitStartTime >= waitDuration) {
      state = STATE_GO;
      goTime = millis();
    }
  } else if (state == STATE_GO) {
    background(40, 180, 70);
    drawMessage("TUPLOKA!", "");
  } else if (state == STATE_TOO_EARLY) {
    background(230, 140, 30);
    drawMessage("Ga una2 man ka!", "usab usab");
  } else {
    background(40, 60, 120);
    drawMessage("Ang Oras nimo: " + lastReaction + " ms", "G paka? Tuploka lang");
  }

  drawHistory();
  drawStats();
}

// Handles all mouse clicks depending on the current state
void mousePressed() {
  if (state == STATE_START) {
    // Only the START button works; clicks elsewhere are ignored
    if (isInside(mouseX, mouseY, BTN_X, BTN_Y, BTN_W, BTN_H)) {
      startRound();
    }
  } else if (state == STATE_WAITING) {
    state = STATE_TOO_EARLY;
  } else if (state == STATE_GO) {
    lastReaction = millis() - goTime;
    addTime(lastReaction);
    state = STATE_RESULT;
  } else {
    // STATE_TOO_EARLY or STATE_RESULT: begin a new round
    startRound();
  }
}

// Handles the keyboard; only R does something, other keys are ignored
void keyPressed() {
  if (key == 'r' || key == 'R') {
    resetScores();
    state = STATE_START;
  }
}

// Begins a round with a random wait of 1.5 to 4 seconds
void startRound() {
  state = STATE_WAITING;
  waitStartTime = millis();
  waitDuration = int(random(1500, 4000));
}

// Returns true if the point (px, py) is inside the given rectangle
boolean isInside(int px, int py, int x, int y, int w, int h) {
  return px > x && px < x + w && py > y && py < y + h;
}

// Stores a new time; when the array is full, the oldest time is dropped
void addTime(int newTime) {
  if (savedCount < history.length) {
    history[savedCount] = newTime;
    savedCount++;
  } else {
    for (int i = 0; i < history.length - 1; i++) {
      history[i] = history[i + 1]; // shift everything one place left
    }
    history[history.length - 1] = newTime;
  }
}

// Returns the fastest time in the array, or 0 if there are none
int bestTime(int[] times, int count) {
  if (count == 0) {
    return 0;
  }
  int best = times[0];
  for (int i = 1; i < count; i++) {
    if (times[i] < best) {
      best = times[i];
    }
  }
  return best;
}

// Returns the average of the stored times, or 0 if there are none
float averageTime(int[] times, int count) {
  if (count == 0) {
    return 0;
  }
  int total = 0;
  for (int i = 0; i < count; i++) {
    total += times[i];
  }
  return (float) total / count;
}

// Clears all saved times
void resetScores() {
  savedCount = 0;
  for (int i = 0; i < history.length; i++) {
    history[i] = 0;
  }
}

// Draws the main message in the center of the screen
void drawMessage(String title, String subtitle) {
  fill(255);
  textAlign(CENTER, CENTER);
  textSize(36);
  text(title, width / 2, 110);
  textSize(18);
  text(subtitle, width / 2, 160);
}

// Draws the START button; it lightens when the mouse hovers over it
void drawStartButton() {
  if (isInside(mouseX, mouseY, BTN_X, BTN_Y, BTN_W, BTN_H)) {
    fill(255, 220, 80);
  } else {
    fill(255, 190, 40);
  }
  rect(BTN_X, BTN_Y, BTN_W, BTN_H, 10);
  fill(0);
  textAlign(CENTER, CENTER);
  textSize(24);
  text("START", BTN_X + BTN_W / 2, BTN_Y + BTN_H / 2);
}

// Draws the list of last attempts in the bottom-left corner
void drawHistory() {
  fill(255);
  textAlign(LEFT, TOP);
  textSize(16);
  text("Last attempts:", 20, 290);
  for (int i = 0; i < savedCount; i++) {
    text((i + 1) + ". " + history[i] + " ms", 20, 312 + i * 18);
  }
}

// Draws best and average time in the bottom-right corner
void drawStats() {
  fill(255);
  textAlign(RIGHT, TOP);
  textSize(16);
  text("Best: " + bestTime(history, savedCount) + " ms", width - 20, 290);
  text("Average: " + nf(averageTime(history, savedCount), 0, 0) + " ms", width - 20, 312);
  text("Press R to reset", width - 20, 366);
}
