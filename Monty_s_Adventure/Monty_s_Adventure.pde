
PImage home, monty, gamebg, pipe;

// Different game states
int STATE_WELCOME = 0;
int STATE_PLAYING = 1;
int STATE_GAME_OVER = 2;
int gameState = STATE_WELCOME;

// Variables for bird movement
float birdY, birdVelocity;
float gravity = 0.6;
float jumpStrength = -9;

// Variables for pipes
float pipeX;
float pipeGapY;
float pipeGap = 240;   // Space between top and bottom pipe
float pipeWidth = 80;
float pipeSpeed = 4;

// Score tracking
int score = 0;
boolean passedPipe = false;

void setup() {
  size(500, 800);

  // Loading all images used in the game
  home = loadImage("home.png");
  monty = loadImage("monty.png");
  gamebg = loadImage("gamebg.png");
  pipe = loadImage("pipe.png");

  // Start game with default values
  resetGame();
}


void draw() {

  // Background image
  image(gamebg, 0, 0, width, height);

  // Welcome screen
  if (gameState == STATE_WELCOME) {
    drawWelcome();
  } 
  
  // Main gameplay
  else if (gameState == STATE_PLAYING) {
    updateGame();
    displayScene();
    drawScore();
  } 
  
  // Game over screen
  else if (gameState == STATE_GAME_OVER) {
    displayScene();
    drawGameOver();
  }
}


void updateGame() {

  // Bird falls because of gravity
  birdVelocity += gravity;
  birdY += birdVelocity;

  // Pipe moves left continuously
  pipeX -= pipeSpeed;

  // Reset pipe when it leaves screen
  if (pipeX < -pipeWidth) {
    pipeX = width;

    // Random gap position each time
    pipeGapY = random(height * 0.3, height * 0.7);

    passedPipe = false;
  }


  float birdX = 100;
  float birdHBW = 50;
  float birdHBH = 50;

  // Check if bird touches top or bottom
  if (birdY < 0 || birdY + birdHBH > height) {
    gameState = STATE_GAME_OVER;
  }

  // Check collision with pipes
  if (birdX + birdHBW > pipeX && birdX < pipeX + pipeWidth) {

    float gapTop = pipeGapY - pipeGap/2;
    float gapBottom = pipeGapY + pipeGap/2;

    // Small extra margin so game feels fair
    float gracePadding = 15;

    if (birdY + 10 < gapTop + gracePadding || birdY + birdHBH > gapBottom - gracePadding) {
      gameState = STATE_GAME_OVER;
    }
  }

  // Increase score after passing pipe
  if (!passedPipe && pipeX + pipeWidth < birdX) {
    score++;
    passedPipe = true;
  }
}

/* ---------------- DRAW GAME OBJECTS ---------------- */
void displayScene() {

  float pipeStretchHeight = 600;

  // Draw top pipe
  pushMatrix();
  translate(pipeX + pipeWidth/2, pipeGapY - pipeGap/2);
  scale(1, -1); // Flip pipe upside down
  image(pipe, -pipeWidth/2, 0, pipeWidth, pipeStretchHeight);
  popMatrix();

  // Draw bottom pipe
  image(pipe, pipeX, pipeGapY + pipeGap/2, pipeWidth, pipeStretchHeight);

  // Draw bird
  image(monty, 100, birdY, 70, 70);
}

/* ---------------- WELCOME SCREEN ---------------- */
void drawWelcome() {

  // Logo in center
  imageMode(CENTER);
  image(home, width/2, height/2 - 120, 360, 200);
  imageMode(CORNER);

  // Floating bird effect
  float floatingBirdY = height/2 + 20 + sin(frameCount * 0.1) * 15;
  image(monty, width/2 - 35, floatingBirdY, 70, 70);

  // Start instructions
  fill(255);
  textAlign(CENTER);
  textSize(28);
  text("Press SPACE to Start", width/2, height - 120);
}


void drawScore() {
  fill(255);
  textAlign(CENTER, TOP);
  textSize(50);
  text(score, width/2, 50);
}


void drawGameOver() {

  // Transparent dark background
  fill(0, 150);
  rect(0, 0, width, height);

  // Game over title
  fill(255, 0, 0);
  textAlign(CENTER, CENTER);
  textSize(60);
  text("GAME OVER", width/2, height/2 - 60);

  // Final score
  fill(255);
  textSize(30);
  text("Final Score: " + score, width/2, height/2);

  // Restart instruction
  text("Press R to Restart", width/2, height/2 + 60);
}


void keyPressed() {

  // Space starts game and makes bird jump
  if (key == ' ') {

    if (gameState == STATE_WELCOME) {
      gameState = STATE_PLAYING;
    }

    if (gameState == STATE_PLAYING) {
      birdVelocity = jumpStrength;
    }
  }

  // Restart only after losing
  if (key == 'r' || key == 'R') {

    if (gameState == STATE_GAME_OVER) {
      resetGame();
      gameState = STATE_WELCOME;
    }
  }
}


void resetGame() {

  // Bird starting position
  birdY = height/2 - 50;
  birdVelocity = 0;

  // Pipe starting position
  pipeX = width;
  pipeGapY = random(height * 0.3, height * 0.7);

  // Reset score
  score = 0;
  passedPipe = false;
}
