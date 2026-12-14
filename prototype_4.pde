//Счёт и бонусы
int score = 0;
int bonus = 0;

//Состояние программы: 0 = главное меню, 1 = настройки, 2 = игра
int gameState = 0;

//Настройки
int volume = 50; //громкость от 0 до 100 — (когда добавим звук)
int winW = 700;  //текущий размер окна
int winH = 300;

//Базовый размер игрового мира 
int baseW = 700;
int baseH = 300;

//Движение героя
float HeroX = 75;
float HeroY = 242;
float HeroSize = 30; 
//HeroBottom = HeroY + HeroSize / 2 242 + 15
float HeroSpeed = 5;
float HeroYSpeed = 0;

int stepTimer = 0;
float stepInterval = 10;
boolean leftForward = true;

//Проверка в воздухе ли кот
boolean isJumping = false;

//Физика
float gravity = 0.6;
float jumpSpeed = -12;
float groundY = 200;

//Проверка пола
boolean onGround = true;

//Движение препятствий
float trashX = 600; //Мусорка
float treeX = 300;//Дерево
float boxX = 800; //Коробки
float dryerX = 1200; //Сушилка
float coneX = 1600; //Конусы
float speed = 1;

//Бонус
float bonusX = 525;
float bonusY = 100;
float bonusSize = 70;

//Проверка бонуса
boolean bonusActive = true;

//Проверка пауза 
boolean paused = false;

//Кнопка в меню GameOver
float gameOverBtnY = 180;

//Проверка завершения игры 
boolean gameOver = false;

//Кнопка паузы 
float pauseBtnY = 15;
float pauseBtnW = 45;
float pauseBtnH = 30;

//Кнопки меню паузы
float btnW = 200;
float btnH = 40;

//ПРОДОЛЖИТЬ
float contY = 95;   

//ЗАНОВО
float restY = 140; 

//В МЕНЮ
float toMenuY = 185; 

//ВЫХОД
float exitY = 230; 

//Кнопки главного меню
float menuBtnW = 220;
float menuBtnH = 45;
float menuStartY = 110;
float menuSettingsY = 170;
float menuExitY = 230;

//Кнопки настроек
float setBtnW = 110;
float setBtnH = 35;

//Три варианта размера окна (внутри экрана настроек)
float size1X = 70;  
float size2X = 210; 
float size3X = 350; 
float sizeY = 105;

//Кнопки громкости
float volMinusX = 190;
float volPlusX = 420;
float volY = 165;
float volBtnW = 45;

//Кнопка НАЗАД
float backY = 230;
float backW = 110;

//Смена механики кота
int viewMode = 0; //0 = вид сбоку( стандарт), 1 = вид сверху
int nextModeScore = 5000; //Очки за переключение

//для хранение картинки
PImage coinImg;
PImage forestBg;

//2 локация
int location = 0;
int nextLocationScore = 600;

//Уровень сложности
int difficulty = 0;

//Порог для повышения сложности
int scoreThreshold = 600;

void setup() {
  size(700, 300);
  coinImg = loadImage("puba.png");
  forestBg = loadImage("cakyra.png");
}

//Масштаб мира: во сколько раз окно больше базовых 700 пикселей по ширине
float worldScale() {
  return width / float(baseW);
}

//Смещение по вертикали, чтобы мир прижался к низу окна (сверху остаётся небо)
float worldShiftY() {
  return height - baseH * worldScale();
}

//Горизонтальное центрирование кнопок
float menuCX()  { return width / 2 - menuBtnW / 2; }
float pauseCX() { return width / 2 - btnW / 2; }
float sizeOffX() { return width / 2 - 265; }   //центр ряда из трёх кнопок размеров
float volOffX()  { return width / 2 - 327.5; } //центр ряда кнопок громкости
float backCX()   { return width / 2 - backW / 2; }

void draw() {
  background(0, 50, 150);
  
  //Главное меню
  if (gameState == 0) {
    drawMenu();
  }
  
  //Настройки
  else if (gameState == 1) {
    drawSettings();
  }
  
  //Игра
  else {
    //Пока пауза и нет проигрыша - все стоит 
    if (!paused && !gameOver) {
      updatePlayer();
    }
    
    //Рисуем мир с масштабированием под текущий размер окна
    pushMatrix();
    translate(0, worldShiftY());
    scale(worldScale());
    
    drawWorld();
    drawObject();
    drawHero();
    drawHUD();
    
    popMatrix();
    
    //Экран проигрыша поверх всего
    if (gameOver) {
      drawGameOver();
    }
    
    //Меню паузы поверх всего
    else if (paused) {
      drawPause();  
    } 
    
    //Kнопка паузы
    else {
      drawBtn("II", width - pauseBtnW - 15, pauseBtnY, pauseBtnW, pauseBtnH);  
    }
  }
}

void updatePlayer() {
  
  //Начисление очков за пройденное расстояние
  score = score + 1;
  
  //Увеличиваем базовую скорость препятствий
  if (score > (difficulty + 1) * scoreThreshold) {
    difficulty = difficulty + 1;
    speed = speed + 0.5;
    
    //Ускоряем анимацию лапок при увеличении уровня сложности
    stepInterval = constrain(10 - speed * 1.5, 3, 10);
    
    //локация
    if (location == 0 && score >=
    nextLocationScore) {
      location = 1;
    }
  }
  
  //Движение препятствий
  trashX = trashX - speed;
  treeX = treeX - speed;
  boxX = boxX - speed;
  dryerX = dryerX - speed;
  coneX = coneX - speed;
  
  //Движение бонуса вместе с препятствиями 
  //bonusX = bonusX - speed;
  
  //Чем выше уровень сложности, тем меньше разброс появления
  //Но не даём упасть ниже 100, чтобы препятствия не спавнились друг на друге
  float minDistance = 100;
  
  //Уменьшение разброса с каждым уровнем
  float maxDistance = max(150, 400 - difficulty * 30);
  
  //Появляются в случайном месте справа (правый край мира - 700)
  if (trashX < -150) {
    trashX = baseW + random(minDistance, maxDistance);
  }
  
  if (treeX < -150) {
    treeX = baseW + random(minDistance, maxDistance);
  }
  
  if (boxX < -150) {
    boxX = baseW + random(minDistance, maxDistance);
  }
  
  if (dryerX < -150) {
    dryerX = baseW + random(minDistance, maxDistance);
  }
  
  if (coneX < -150) {
    coneX = baseW + random(minDistance, maxDistance);
  }
  
  //Управление героем
  if (keyPressed && (key == 'a' || key == 'A')) {
     HeroX = HeroX - HeroSpeed;
  }
  
  if (keyPressed && (key == 'd' || key == 'D')) {
    HeroX = HeroX + HeroSpeed;
  }
  
  //Не даём герою уйти за границы мира
  HeroX = constrain(HeroX, HeroSize / 2, baseW - HeroSize / 2);
  
  //Гравитация
  HeroYSpeed = HeroYSpeed + gravity; 
  HeroY = HeroY + HeroYSpeed; 
  
  //Чтобы можно было бегать по препятствиям
  onGround = false;
  
  //Проверка границ земли
  if (HeroY >= groundY) { 
    HeroY = groundY;
    HeroYSpeed = 0;
    onGround = true;
  }
  
  //Проверка, чтобы кот мог стоять на мусорке
  float TrashLeft = trashX - 10;
  float TrashRight = trashX + 110;
  float TrashTop = 200;
  
  float HeroFeet = HeroY + 59; //Лапа: центр y + 42, высота 34. Низ лап = 42 + 34 / 2
  
  if (HeroX + HeroSize / 2 > TrashLeft && HeroX - HeroSize / 2 < TrashRight) {
    
    if (HeroFeet >= TrashTop && HeroFeet <= TrashTop + 20 && HeroYSpeed >= 0) {
      
      //Ставим кота ровно на крышку
      HeroY = TrashTop - 59;
      HeroYSpeed = 0;
      onGround = true;
    }
  }
  
  //Проверка, чтобы кот мог стоять на дереве
  float TreeLeft = treeX;
  float TreeRight = treeX + 110;
  float TreeTop = 230;
  
  if (HeroX + HeroSize / 2 > TreeLeft && HeroX - HeroSize / 2 < TreeRight) {
    
    if (HeroFeet >= TreeTop && HeroFeet <= TreeTop + 20 && HeroYSpeed >= 0) {
      
      //Ставим кота ровно на дерево
      HeroY = TreeTop - 59;
      HeroYSpeed = 0;
      onGround = true;
    }
  }
  
  //Проверка, чтобы кот мог стоять на коробках
  if (HeroX + HeroSize / 2 > boxX && HeroX - HeroSize / 2 < boxX + 70) {
    if (HeroFeet >= 230 && HeroFeet <= 250 && HeroYSpeed >= 0) {
      HeroY = 230 - 59;
      HeroYSpeed = 0;
      onGround = true;
    }
  }
  
  //Проверка, чтобы кот мог стоять на сушилке
  if (HeroX + HeroSize / 2 > dryerX && HeroX - HeroSize / 2 < dryerX + 70) {
    if (HeroFeet >= 220 && HeroFeet <= 240 && HeroYSpeed >= 0) {
      HeroY = 220 - 59;
      HeroYSpeed = 0;
      onGround = true;
    }
  }
  
  //Бонус
  if (bonusActive) {
    
    //Считаем расстояние между центром героя и центром бонуса
    float d = dist(HeroX, HeroY, bonusX, bonusY);
    
    //Если расстояние меньше суммы их радиусов - они пересеклись
    if (d < (HeroSize / 2 + bonusSize / 2)) { 
      
      //Увеличиваем счетчик монет
      bonus = bonus + 1;
      
      //Перенос бонуса в рандомное место (в пределах мира 700)
      bonusX = random(100, baseW - 100);
      bonusY = random(50, 150);
    }
  }
  
  //Анимация лап
  if (!onGround) {
    stepTimer = 0;
  }
  
  else {
    stepTimer = stepTimer + 1;
    
    if (stepTimer >= (int)stepInterval) {
      stepTimer = 0;
      leftForward = !leftForward;
    }
  }
  
  //Проверка столкновения с препятствиями
  check();
}

void check() {
  
  //Хитбокс героя(упрощённфй квадрат вокруг героя)
  float HeroLeft = HeroX - HeroSize / 2;
  float HeroRight = HeroX + HeroSize / 2;
  float HeroTop = HeroY - HeroSize / 2;
  float HeroBottom = HeroY + 59; 

  //Хитбокс мусорки
  float trashLeft = trashX - 10;
  float trashRight = trashX - 10 + 120;
  float trashTop = 200;
  float trashBottom = 250;

  //При столкновении игра завершается
  if (HeroRight > trashLeft && HeroLeft < trashRight && HeroBottom > trashTop && HeroTop < trashBottom) {
    
    //Если ноги кота находятся ниже уровня крышки мусорки - это удар
    if (HeroBottom > trashTop - 5) {
      gameOver = true;
    }
  }
  
  //Хитбокс дерева
  float treeLeft = treeX;
  float treeRight = treeX + 110;
  float treeTop = 230;
  float treeBottom = 260;
  
  //Столкновение с деревом
  if (HeroRight > treeLeft && HeroLeft < treeRight && HeroBottom > treeTop && HeroTop < treeBottom) {
    
    if (HeroBottom > treeTop + 5) {
      gameOver = true;
    }
  }
  
  //Хитбокс коробок
  float boxLeft = boxX;
  float boxRight = boxX + 70;
  float boxTop = 230;
  float boxBottom = 260;
  
  //Столкновение с коробками
  if (HeroRight > boxLeft && HeroLeft < boxRight && HeroBottom > boxTop && HeroTop < boxBottom) {
    if (HeroBottom > boxTop + 5) {
      gameOver = true;
    }
  }
  
  //Хитбокс сушилки
  float dryerLeft = dryerX;
  float dryerRight = dryerX + 70;
  float dryerTop = 220;
  float dryerBottom = 260;
  
  //Столкновение с сушилкой
  if (HeroRight > dryerLeft && HeroLeft < dryerRight && HeroBottom > dryerTop && HeroTop < dryerBottom) {
    if (HeroBottom > dryerTop + 5) {
      gameOver = true;
    }
  }
  
   //Хитбокс конусов
  float coneLeft = coneX;
  float coneRight = coneX + 40;
  float coneTop = 230;
  float coneBottom = 260;
  
  //Столкновение с конусами
  if (HeroRight > coneLeft && HeroLeft < coneRight && HeroBottom > coneTop && HeroTop < coneBottom) {
    if (HeroBottom > coneTop + 5) {
      gameOver = true;
    }
  }
}

//Клик мышью 
void mousePressed() {
  
  //Клики в главном меню
  if (gameState == 0) {
    
    //НАЧАТЬ ИГРУ
    if (overRect(menuCX(), menuStartY, menuBtnW, menuBtnH)) {
      resetGame();
      gameState = 2;
    } 
    
    //НАСТРОЙКИ
    else if (overRect(menuCX(), menuSettingsY, menuBtnW, menuBtnH)) {
      gameState = 1;
    } 
    
    //ВЫХОД
    else if (overRect(menuCX(), menuExitY, menuBtnW, menuBtnH)) {
      exit();
    }
  }
  
  //Клики в настройках
  else if (gameState == 1) {
    
    //Три размера окна
    if (overRect(size1X + sizeOffX(), sizeY, setBtnW, setBtnH)) {
      winW = 700; winH = 300;
      surface.setSize(winW, winH);
    } 
    
    else if (overRect(size2X + sizeOffX(), sizeY, setBtnW, setBtnH)) {
      winW = 900; winH = 450;
      surface.setSize(winW, winH);
    } 
    
    else if (overRect(size3X + sizeOffX(), sizeY, setBtnW, setBtnH)) {
      winW = 1100; winH = 600;
      surface.setSize(winW, winH);
    } 
    
    //Громкость: минус и плюс
    else if (overRect(volMinusX + volOffX(), volY, volBtnW, setBtnH)) {
      volume = volume - 10;
      volume = constrain(volume, 0, 100);
    } 
    
    else if (overRect(volPlusX + volOffX(), volY, volBtnW, setBtnH)) {
      volume = volume + 10;
      volume = constrain(volume, 0, 100);
    } 
    
    //НАЗАД в меню
    else if (overRect(backCX(), backY, backW, setBtnH)) {
      gameState = 0;
    }
  }
  
  //Клики в игре
  else {
    
    if (gameOver) {
      
      if (overRect(pauseCX(), gameOverBtnY, btnW, btnH)) {
        resetGame();
      }
    }
    
    else if (paused) {
      
      //Продолжить
      if (overRect(pauseCX(), contY, btnW, btnH)) {
        paused = false;              
      } 
      
      //Начать заново
      else if (overRect(pauseCX(), restY, btnW, btnH)) {
        resetGame();                 
        paused = false;
      } 
      
      //Выйти в главное меню
      else if (overRect(pauseCX(), toMenuY, btnW, btnH)) {
        paused = false;
        gameState = 0;
      } 
      
      //Закрыть окно игры
      else if (overRect(pauseCX(), exitY, btnW, btnH)) {
        exit();                      
      }
    } 
    
    //Включить паузу
    else {
      
      if (overRect(width - pauseBtnW - 15, pauseBtnY, pauseBtnW, pauseBtnH)) {
        paused = true;               
      }
    }
  }
}

//Проверка: курсор над прямоугольником
boolean overRect(float x, float y, float w, float h) {
  return mouseX >= x && mouseX <= x + w && mouseY >= y && mouseY <= y + h;
}

//Прыжок + клавиши паузы как запасной вариант
void keyPressed() {
  
  //Клавиатура работает только внутри игры, не в меню
  if (gameState != 2) {
    return;
  }
  
  if (key == 'p' || key == 'P') {
    if (!gameOver) {
      paused = !paused;
    }
    return;
  }
  
  //На паузе прыжок не работает
  if (paused) {
    if (key == 'c' || key == 'C') {
      paused = false;
    } 
    
    else if (key == 'r' || key == 'R') {resetGame();
      paused = false;
    } 
    
    else if (key == 'q' || key == 'Q') {
      paused = false;
      gameState = 0;
    }
    return;   
  }
  
  //Прыжок
  if (key == ' ' && onGround && !gameOver) {
    HeroYSpeed = jumpSpeed;
    onGround = false;
  }
}

//Главное меню
void drawMenu() {
  
  //Фон меню - тот же город, что и в игре, но с масштабированием
  pushMatrix();
  translate(0, worldShiftY());
  scale(worldScale());
  drawWorld();
  popMatrix();
  
  //Затемнение, чтобы кнопки читались
  fill(0, 120);
  rect(0, 0, width, height);
  
  fill(255);
  textSize(40);
  textAlign(CENTER, CENTER);
  text("МЕНЮ", width / 2, 45);
  
  drawBtn("НАЧАТЬ ИГРУ", menuCX(), menuStartY, menuBtnW, menuBtnH);
  drawBtn("НАСТРОЙКИ", menuCX(), menuSettingsY, menuBtnW, menuBtnH);
  drawBtn("ВЫХОД", menuCX(), menuExitY, menuBtnW, menuBtnH);
  
  textAlign(LEFT, BASELINE);
}

//Экран настроек
void drawSettings() {
  
  fill(0, 120);
  rect(0, 0, width, height);
  
  fill(255);
  textSize(32);
  textAlign(CENTER, CENTER);
  text("НАСТРОЙКИ", width / 2, 40);
  
  textSize(16);
  text("Размер окна:", width / 2, 80);
  
  //Три кнопки размеров (активный размер — жёлтый)
  drawSizeBtn("700x300", size1X + sizeOffX(), sizeY, winW == 700);
  drawSizeBtn("900x450", size2X + sizeOffX(), sizeY, winW == 900);
  drawSizeBtn("1100x600", size3X + sizeOffX(), sizeY, winW == 1100);
  
  textSize(16);
  text("Громкость звука: " + volume + "%", width / 2, 150);
  
  drawBtn("-", volMinusX + volOffX(), volY, volBtnW, setBtnH);
  drawBtn("+", volPlusX + volOffX(), volY, volBtnW, setBtnH);
  
  //Полоска громкости между кнопками
  stroke(255);
  strokeWeight(2);
  line(volMinusX + volOffX() + volBtnW, volY + setBtnH / 2, volPlusX + volOffX(), volY + setBtnH / 2);
  noStroke();
  fill(255, 205, 90);
  float barW = (volPlusX - volMinusX - volBtnW) * volume / 100.0;
  rect(volMinusX + volOffX() + volBtnW, volY + setBtnH / 2 - 3, barW, 6);
  
  drawBtn("НАЗАД", backCX(), backY, backW, setBtnH);
  
  textAlign(LEFT, BASELINE);
}

//Кнопка размера окна: подсвечена, если выбрана
void drawSizeBtn(String label, float x, float y, boolean active) {
  
  if (active) fill(255, 205, 90);
  else        fill(40, 38, 66);
  
  stroke(0);
  strokeWeight(1);
  rect(x, y, setBtnW, setBtnH, 10);
  noStroke();
  fill(255);
  textSize(14);
  textAlign(CENTER, CENTER);
  text(label, x + setBtnW / 2, y + setBtnH / 2);
  
  textAlign(LEFT, BASELINE);
}

  void drawWorld() {
  if (location == 0) {
    drawCityBackground();
  } else {
    drawForestBackground();
  }

  drawGround();

  if (location == 0) {
    drawCityObstacles();
  } else {
    drawForestObstacles();
  }
}

//  ГОРОД 

void drawCityBackground() {
  background(0, 50, 150);

  //Луна
  fill(255,255,0);
  circle(630, 50, 100);

  stroke(0, 0, 0);
  strokeWeight(1);

  //Дома
  fill(100);
  rect(0, 50, 100, 300);
  rect(150, 70, 100, 300);
  rect(250, 30, 100, 300);
  rect(370, 100, 100, 300);
  rect(550, 70, 100, 300);

  //Окна
  fill(255,255,0);
  square(20, 70, 20);
  fill(0);
  square(60, 70, 20);
  square(20, 130, 20);
  square(60, 130, 20);
  square(20, 190, 20);
  fill(255,255,0);
  square(60, 190, 20);
  fill(0);
  square(170, 90, 20);
  fill(255,255,0);
  square(220, 90, 20);
  fill(0);
  square(170, 130, 20);
  square(220, 130, 20);
  fill(255,255,0);
  square(170, 170, 20);
  fill(0);
  square(220, 170, 20);
  square(170, 210, 20);
  square(220, 210, 20);
  square(290, 50, 20);
  fill(255,255,0);
  square(290, 100, 20);
  square(290, 150, 20);
  fill(0);
  square(290, 200, 20);
  fill(255,255,0);
  square(410, 110, 20);
  fill(0);
  square(410, 150, 20);
  square(410, 190, 20);
  fill(255,255,0);
  square(590, 90, 20);
  fill(0);
  square(590, 130, 20);
  fill(255,255,0);
  square(590, 170, 20);
  fill(0);
  square(590, 210, 20);
}

void drawCityObstacles() {
  //Мусорка
  fill(0, 100, 50);
  rect(trashX, 200, 100, 50);
  rect(trashX - 10, 200, 120, 10);
  square(trashX + 10, 190, 10);
  square(trashX + 80, 190, 10);
  line(trashX + 80, 240, trashX + 80, 220);
  line(trashX + 60, 240, trashX + 60, 220);
  line(trashX + 40, 240, trashX + 40, 220);
  line(trashX + 20, 240, trashX + 20, 220);

  //Дерево (городское)
  fill(139, 100, 50);
  quad(treeX, 240, treeX + 100, 230, treeX + 100, 250, treeX, 260);
  quad(treeX, 230, treeX + 50, 260, treeX + 40, 260, treeX, 250);
  quad(treeX + 60, 240, treeX + 110, 240, treeX + 100, 250, treeX + 50, 250);

  //Коробки
  fill(145, 100, 30);
  square(boxX, 230, 40);
  square(boxX + 45, 245, 25);
  fill(143);
  circle(boxX + 60, 257, 8);
  line(boxX + 20, 250, boxX, 230);
  line(boxX + 20, 250, boxX + 40, 230);

  //Сушилка
  strokeWeight(3);
  line(dryerX, 260, dryerX, 220);
  line(dryerX + 70, 260, dryerX + 70, 220);
  line(dryerX, 220, dryerX + 70, 220);
  strokeWeight(1);
  fill(218, 112, 214);
  quad(dryerX + 10, 220, dryerX + 20, 220, dryerX + 15, 240, dryerX + 10, 240);
  fill(127, 255, 212);
  quad(dryerX + 30, 220, dryerX + 40, 220, dryerX + 30, 240, dryerX + 40, 240);
  fill(240, 128, 128);
  quad(dryerX + 50, 220, dryerX + 68, 220, dryerX + 68, 245, dryerX + 50, 245);

  //Конусы
  fill(178, 34, 34);
  triangle(coneX, 230, coneX - 10, 260, coneX + 10, 260);
  triangle(coneX + 20, 230, coneX + 10, 260, coneX + 30, 260);
  strokeWeight(3);
  stroke(255);
  line(coneX - 5, 245, coneX + 5, 245);
  line(coneX - 7, 250, coneX + 7, 250);
  line(coneX + 15, 245, coneX + 25, 245);
  line(coneX + 13, 250, coneX + 27, 250);
  stroke(0);
  strokeWeight(1);
}

//  Япония 

void drawForestBackground() {
  background(175, 238, 238);   //небо

  //Луна 
  fill(255);
  circle(630, 50, 80);

  //Сакура
  imageMode(CORNER);            
image(forestBg, 0, 0, width, height);
}

void drawForestObstacles() {
  //Пень 
  fill(120, 80, 50);
  rect(trashX, 210, 100, 40);
  ellipse(trashX + 50, 210, 120, 25);
  fill(160, 120, 80);
  ellipse(trashX + 50, 210, 90, 18);

  //Куст 
  fill(60, 179, 113);
  circle(treeX + 20, 235, 50);
  circle(treeX + 50, 225, 60);
  circle(treeX + 80, 235, 55);
  circle(treeX + 100, 240, 45);

  //Камни
  fill(130);
  circle(boxX + 20, 248, 35);
  circle(boxX + 55, 252, 25);
  fill(100);
  circle(boxX + 20, 250, 25);

  //Цветочки 
  //Цветочек 1
  fill(255, 100, 150); // Розовый
  circle(dryerX + 10, 235, 12);
  circle(dryerX + 20, 235, 12);
  circle(dryerX + 15, 228, 12);
  circle(dryerX + 15, 242, 12);
  fill(255, 255, 0);   // Жёлтая серединка
  circle(dryerX + 15, 235, 8);
  stroke(0, 150, 0);   // Зелёный стебелёк
  strokeWeight(3);
  line(dryerX + 15, 242, dryerX + 15, 255);
  
  //Цветочек 2 
  noStroke();
  fill(150, 100, 255); // Фиолетовый
  circle(dryerX + 40, 245, 10);
  circle(dryerX + 50, 245, 10);
  circle(dryerX + 45, 238, 10);
  circle(dryerX + 45, 252, 10);
  fill(255, 255, 0);   // Жёлтая серединка
  circle(dryerX + 45, 245, 6);
  stroke(0, 150, 0);   // Зелёный стебелёк
  strokeWeight(3);
  line(dryerX + 45, 252, dryerX + 45, 260);
  noStroke();          // Возвращаем как было
  
  //ежик
  drawHedgehog(350, 220);
}
void drawHedgehog(float x, float y) {
  // 1. Иголки (теперь они сзади, то есть справа)
  fill(80, 60, 50);
  triangle(x + 10, y + 5, x + 25, y - 15, x + 20, y + 15);
  triangle(x + 20, y + 5, x + 40, y - 5,  x + 35, y + 20);
  triangle(x + 30, y + 10, x + 45, y + 10, x + 40, y + 25);
  
  // Спинка
  ellipse(x + 15, y + 15, 45, 30);
  
  // 2. Мордочка (слева)
  fill(220, 180, 140);
  ellipse(x - 10, y + 15, 30, 25);
  
  // 3. Носик (слева)
  fill(0);
  circle(x - 23, y + 12, 6);
  
  // 4. Глазик
  circle(x - 10, y + 10, 4);
  
  // 5. Лапки
  fill(150, 110, 80);
  ellipse(x + 10, y + 28, 10, 8); // задняя
  ellipse(x - 5, y + 28, 8, 6);   // передняя
  
  // 6. Ушко
  fill(200, 160, 120);
  circle(x + 2, y + 8, 8);
}


// ================= ЗЕМЛЯ (общая) =================

void drawGround() {
  if (location == 0) {
    fill(143);          // земля города
  } else {
    fill(60, 179, 113);  // земля японии
  }
  rect(0, 250, baseW, 50);

  stroke(100);
  strokeWeight(2);
  for (int i = 0; i < baseW + 40; i = i + 40) {
    float x = (i - score * speed) % (baseW + 40);
    if (x < 0) {
      x = x + baseW + 40;
    }
    line(x, 260, x + 15, 270);
  }
  stroke(0);
  strokeWeight(1);
}



void drawObject() {
  noStroke();
  
  //рыба
    if (bonusActive) {
    imageMode(CENTER);
    image(coinImg, bonusX, bonusY, bonusSize, bonusSize);
  }
}

void drawHero() {
  
  //Тело
  fill(215, 125, 49);
  ellipse(HeroX - 25, HeroY + 24, 52, 34);
  
  //Голова
  circle(HeroX, HeroY, HeroSize); 
  
  //Уши
  triangle(HeroX, HeroY - 12, HeroX + 17, HeroY - 32,
  HeroX + 15, HeroY - 5); 
  triangle(HeroX - 12, HeroY - 5, HeroX - 15, HeroY - 32,
  HeroX + 4, HeroY -12);
  fill(255, 192, 203);
  triangle(HeroX + 5, HeroY - 17, HeroX + 13, HeroY - 22,
  HeroX + 12, HeroY - 10);
  triangle(HeroX - 10, HeroY - 10, HeroX - 11, HeroY - 22,
  HeroX - 2, HeroY - 17);
  
  //Ноги
  fill(215, 125, 49);
 
  //Аминация лап
  if (onGround) {
    float leftLegX  = HeroX - 15;
    float rightLegX = HeroX - 40;
  
    // Наклоняем ноги вперёд/назад в зависимости от шага
    if (leftForward) {
      
      // Левая лапа выносится вперёд (наклон вправо)
      quad(leftLegX - 6, HeroY + 25, leftLegX + 6, HeroY + 25, leftLegX + 12, HeroY + 59, leftLegX, HeroY + 59);
         
      // Правая лапа отставляется назад (наклон влево)
      quad(rightLegX - 6, HeroY + 25, rightLegX + 6, HeroY + 25, rightLegX, HeroY + 59, rightLegX - 12, HeroY + 59);
    } 
    
    else {
      
      // Левая лапа назад (наклон влево)
      quad(leftLegX - 6, HeroY + 25, leftLegX + 6, HeroY + 25, leftLegX, HeroY + 59, leftLegX - 12, HeroY + 59);
         
      // Правая лапа вперёд (наклон вправо)
      quad(rightLegX - 6, HeroY + 25, rightLegX + 6, HeroY + 25, rightLegX + 12, HeroY + 59, rightLegX, HeroY + 59);
    }
  } 
  
  else {
    
    //Прыжок с вытянутыми лапами
    // Задняя лапа (назад)
    quad(HeroX - 45, HeroY + 25, HeroX - 35, HeroY + 25, HeroX - 50, HeroY + 55, HeroX - 60, HeroY + 55);
       
    // Передняя лапа (вперёд)
      quad(HeroX - 20, HeroY + 25, HeroX - 10, HeroY + 25, HeroX, HeroY + 55, HeroX - 10, HeroY + 55);
  }
  
  //Хвост
  ellipse(HeroX - 55, HeroY + 24, 34, 8); 
  
  //Глаза
  fill(0, 0, 0); 
  circle(HeroX - 5, HeroY - 2, HeroSize - 24);
  circle(HeroX + 13, HeroY - 2, HeroSize - 24);
  
  //Нос
  fill(255, 192, 203);
  triangle(HeroX - 1, HeroY + 1, HeroX + 2, HeroY + 7, HeroX + 5, HeroY + 1); 
}

void drawHUD() {
  fill(255);
  
  //Счёт
  textSize(20);
  text("Score: " + score, 15, 30);
  
  textSize(16);
  text("Бонусы: " + bonus, 15, 55);
  text("First prototype", 15, 75);
}

//Рисует и подсвечивает под курсором
void drawBtn(String label, float x, float y, float w, float h) {
  
  //Проверка надодится ли курсор на этой кнопке
  if (overRect(x, y, w, h))
  fill(255, 205, 90);
  
  else 
  fill(40, 38, 66);
  stroke(0);
  strokeWeight(1);
  rect(x, y, w, h, 10);
  noStroke();
  fill(255);
  textSize(16);
  textAlign(CENTER, CENTER);
  text(label, x + w / 2, y + h / 2);
  
  //Вернуть стандартное выравнивание текста
  textAlign(LEFT, BASELINE);  
}

//Меню паузы поверх затемнения
void drawPause() {
  fill(0, 150);
  rect(0, 0, width, height);
  
  fill(255);
  textSize(32);
  textAlign(CENTER, CENTER);
  text("ПАУЗА", width / 2, 50);
  
  //Рисуем кнопки
  drawBtn("ПРОДОЛЖИТЬ", pauseCX(), contY, btnW, btnH);
  drawBtn("НАЧАТЬ ЗАНОВО", pauseCX(), restY, btnW, btnH);
  drawBtn("В МЕНЮ", pauseCX(), toMenuY, btnW, btnH);
  drawBtn("ВЫЙТИ ИЗ ИГРЫ", pauseCX(), exitY, btnW, btnH);
  
  textAlign(LEFT, BASELINE);
}

//Проигрыш
void drawGameOver() {
  fill(100, 0, 0 , 200);
  rect(0, 0, width, height);
  
  fill(255);
  textSize(36);
  textAlign(CENTER, CENTER);
  text("GAME OVER", width / 2, 50);
  
  textSize(20);
  text("Ваш счёт: " + score, width / 2, 100);
  text("Собрано бонусов: " + bonus, width / 2, 130);
  
  drawBtn("ПОПРОБОВАТЬ СНОВА", pauseCX(), gameOverBtnY, btnW, btnH);
  textAlign(LEFT, BASELINE);
}

//Сброс всего к начальным значениям
void resetGame() {
  score = 0;
  
  speed = 1;
  difficulty = 0;
  
  stepInterval = 10;
  stepTimer = 0;
  leftForward = true;
  
  HeroX = 75;
  HeroY = 242;
  HeroYSpeed = 0;
  onGround = true;
  
  trashX = 800;
  treeX = 400;
  boxX = 1000; 
  dryerX = 1300;
  coneX = 1600; 
  
  bonusX = 525;
  bonusY = 100;
  bonusActive = true;
  
  gameOver = false;
  paused = false;
}
