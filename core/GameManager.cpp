#include "GameManager.h"

#include <algorithm>
#include <QDebug>

GameManager::GameManager()
{
    m_lockTimer.setSingleShot(true);
    m_lockTimer.setInterval(100);
    connect(&m_lockTimer, &QTimer::timeout, this, &GameManager::finishLockPiece);

    m_resetTimer.setInterval(40);
    connect(&m_resetTimer, &QTimer::timeout, this, &GameManager::advanceResetAnimation);

    m_tickTimer.setInterval(m_tickInterval);
    connect(&m_tickTimer, &QTimer::timeout, this, &GameManager::onTick, Qt::UniqueConnection);

    initSounds();
    init();
    
    playSound(m_startSound);
}


bool GameManager::idle() const
{
    // 未开始、未结束，表示正在等待开始游戏
    return !m_running && !m_gameOver && !m_resetting;
}

int GameManager::score() const
{
    return m_score;
}

int GameManager::clearedLines() const
{
    return m_clearedLines;
}

int GameManager::highScore() const
{
    return m_highScore;
}

int GameManager::startLines() const
{
    return m_startLines;
}

int GameManager::level() const
{
    return m_level;
}

int GameManager::nextType() const
{
    return m_nextType;
}

bool GameManager::paused() const
{
    return m_paused;
}

bool GameManager::soundEnabled() const
{
    return m_soundEnabled;
}

QVariantList GameManager::cells() const
{
    return m_cells;
}

void GameManager::togglePause()
{
    if (!m_running || m_gameOver) return;

    m_paused = !m_paused;
    if (m_paused) m_tickTimer.stop();
    else m_tickTimer.start();

    emit pausedChanged();
}

void GameManager::toggleSound()
{
    m_soundEnabled = !m_soundEnabled;
    emit soundEnabledChanged();
}

void GameManager::resetGame()
{
    if (m_resetting) return;

    const bool wasIdle = idle();

    m_tickTimer.stop();
    m_lockTimer.stop();

    m_resetting = true;
    m_running = false;
    m_pieceLocked = false;
    m_resetSteps = 0;

    if (m_paused) {
        m_paused = false;
        emit pausedChanged();
    }

    if (wasIdle) {
        m_cells.fill(0, Board::Rows * Board::Cols);
        emit cellsChanged();
    }

    emit idleChanged();
    m_resetTimer.start();
    playSound(m_startSound);
}

void GameManager::drop()
{
    if (m_resetting || m_gameOver || m_paused || m_pieceLocked)
        return;

    // 如果游戏未在运行中则开始游戏
    if (!m_running) {
        startGame();
        return;
    }

    if (!canControlPiece())
        return;

    while (tryMovePiece(0, 1)) {
        // 持续下移，直到无法继续。
    }

    // 播放下降音效
    playSound(m_dropSound);

    // 立即固定，进入变红和生成下一块的流程
    lockPiece();
}

void GameManager::rotateCW()
{
    if (!canControlPiece())
        return;

    Piece piece = m_piece;
    piece.rotateCW();

    if (!canPlacePiece(piece))
        return;

    m_piece = piece;
    refreshCells();

    // 播放方块旋转音效
    playSound(m_rotateSound);
}

void GameManager::moveLeft()
{
    if (!canControlPiece())
        return;

    if (tryMovePiece(-1, 0))
        playSound(m_moveSound);
}

void GameManager::moveRight()
{
    if (!canControlPiece())
        return;

    if (tryMovePiece(1, 0))
        playSound(m_moveSound);
}

void GameManager::moveDown()
{
    if (!canControlPiece())
        return;

    if (tryMovePiece(0, 1))
        playSound(m_moveSound);
}

void GameManager::increaseStartLines()
{
    m_startLines = (m_startLines + 1) % (MaxStartLines + 1);
    emit startLinesChanged();
}

void GameManager::decreaseStartLines()
{
    m_startLines = m_startLines > 0 ? m_startLines - 1 : MaxStartLines;
    emit startLinesChanged();
}

void GameManager::increaseLevel()
{
    m_level = m_level % MaxLevel + 1;
    m_startLevel = m_level;
    emit levelChanged();
}

void GameManager::decreaseLevel()
{
    m_level = m_level > 1 ? m_level - 1 : MaxLevel;
    m_startLevel = m_level;
    emit levelChanged();
}

void GameManager::init()
{
    m_running = false;
    m_gameOver = false;

    m_score = 0;
    m_clearedLines = 0;
    emit scoreChanged();
    emit clearedLinesChanged();

    // 恢复为开始的游戏等级
    if (m_level != m_startLevel) {
        m_level = m_startLevel;
        emit levelChanged();
    }

    m_board.reset();
    m_cells.fill(0, Board::Rows * Board::Cols);

    m_tickTimer.stop();

    m_piece = createRandomPiece();
    m_nextPiece = createRandomPiece();
    m_nextType = m_nextPiece.type();
    emit nextTypeChanged();

    refreshCells();

    // 向qml段发送待机状态
    emit idleChanged();
}

void GameManager::initSounds()
{
    auto load = [](QSoundEffect &sound, const QString &name) {
        const QString path = QStringLiteral("qrc:/Tetris/resources/sounds/%1.wav").arg(name);
        sound.setSource(QUrl(path));
        sound.setVolume(0.5f);
    };

    load(m_moveSound, QStringLiteral("move"));
    load(m_rotateSound, QStringLiteral("rotate"));
    load(m_dropSound, QStringLiteral("drop"));
    load(m_clearSound, QStringLiteral("clear"));
    load(m_startSound, QStringLiteral("start"));
    load(m_gameOverSound, QStringLiteral("game-over"));
}

void GameManager::playSound(QSoundEffect &sound)
{
    if (m_soundEnabled)
        sound.play();
}

void GameManager::advanceResetAnimation()
{
    if (m_resetSteps >= Board::Rows * 2) {
        m_resetTimer.stop();
        m_resetting = false;

        init();
        return;
    }

    int row;
    int value;

    if (m_resetSteps < Board::Rows) {
        // 前20步从底部往上填充
        row = Board::Rows - m_resetSteps - 1;
        value = 1;
    }
    else {
        // 后20步从顶部往下清空
        row = m_resetSteps - Board::Rows;
        value = 0;
    }

    for (int col=0;col < Board::Cols;col++) {
        m_cells[flattenIndex(row, col)] = value;
    }

    ++m_resetSteps;
    emit cellsChanged();
}

Piece GameManager::createRandomPiece()
{
    const int type = m_randomGenerator.bounded(1, 8);

    const int spawnRow = type == 1 ? 0 : -1;
    const int spawnCol = type == 1 ? 3 : 4;
    return Piece(type, 0, spawnCol, spawnRow);
}

int GameManager::flattenIndex(int row, int col)
{
    return row * Board::Cols + col;
}

void GameManager::refreshCells()
{
    // 先用m_board重新覆盖所有方块
    for (int row=0;row < Board::Rows;row++) {
        for (int col=0;col < Board::Cols;col++) {
            m_cells[flattenIndex(row, col)] = m_board.cell(row, col);
        }
    }

    for (auto cell : m_piece.cells()) {
        // 只绘制已经进入棋盘的部分
        if (cell.row >= 0 && cell.row < Board::Rows &&
            cell.col >= 0 && cell.col < Board::Cols) {
            m_cells[flattenIndex(cell.row, cell.col)] = m_pieceLocked ? 2 : 1;
        }
    }

    emit cellsChanged();
}

bool GameManager::canPlacePiece(Piece piece) const
{
    for (auto cell : piece.cells())
    {
        // 左右边界和底部不能超出棋盘，顶部允许暂时位于棋盘外
        if (cell.col < 0 || cell.col >= Board::Cols ||
            cell.row >= Board::Rows) {
            return false;
        }

        // 只有进入棋盘的部分才需要检查固定方块碰撞
        if (cell.row >= 0 &&
            m_board.cell(cell.row, cell.col) != 0) {
            return false;
        }
    }
    return true;
}

bool GameManager::canControlPiece()
{
    return m_running && !m_paused && !m_gameOver && !m_resetting && !m_pieceLocked;
}

bool GameManager::tryMovePiece(int dx, int dy)
{
    Piece piece = m_piece;
    piece.moveBy(dx, dy);

    if (!canPlacePiece(piece))
        return false;

    m_piece = piece;
    refreshCells();
    return true;
}

void GameManager::lockPiece()
{
    const auto cells = m_piece.cells();

    // 固定时仍有部分位于棋盘外，说明方块已经堆到顶部
    for (const auto &cell : cells) {
        if (cell.row < 0) {
            finishGame();
            return;
        }
    }

    // 将当前方块固定到m_board上
    for (const auto &cell : cells)
        m_board.setCell(cell.row, cell.col, 1);

    m_pieceLocked = true;
    m_tickTimer.stop();

    refreshCells();

    m_lockTimer.start();
}

void GameManager::updateTickInterval()
{
    // 无需执行stop()和start()，setInterval会自动执行
    m_tickTimer.setInterval(TickIntervalsMs[m_level - 1]);
}

// 更新得分
void GameManager::updateScore(int clearedLines)
{
    m_score += 10 + (m_level - 1) * 2;

    static constexpr int ClearPoints[] = {
        0, 100, 300, 700, 1500
    };

    m_score += ClearPoints[clearedLines];
    emit scoreChanged();
}

// 更新当前方块及下一个方块
bool GameManager::spawnPiece()
{
    m_piece = m_nextPiece;

    if (!canPlacePiece(m_piece)) return false;

    // 更新下个方块
    m_nextPiece = createRandomPiece();
    m_nextType = m_nextPiece.type();
    emit nextTypeChanged();
    return true;
}

void GameManager::generateInitialRows()
{
    m_board.reset();

    for (int i =0;i < m_startLines;++i) {
        int minCount = 3;
        int maxCount = 9;

        if (i < 3) {
            minCount = 5;
            maxCount = 8;
        } else if (i < 7) {
            minCount = 4;
        }

        // 随机决定这一行放多少个方块
        const int count = m_randomGenerator.bounded(minCount, maxCount + 1);

        // 初始全部为空，前 count 个格子填入方块
        std::array<int, Board::Cols> line{};
        std::fill_n(line.begin(), count, 1);
        std::shuffle(line.begin(), line.end(), m_randomGenerator);

        const int row = Board::Rows - m_startLines + i;

        for (int col = 0; col <Board::Cols; ++col) {
            m_board.setCell(row, col, line.at(col));
        }
    }

    refreshCells();
}

void GameManager::startGame()
{
    m_running = true;
    // 更新待机状态
    emit idleChanged();

    // 记录开局等级
    m_startLevel = m_level;

    // 根据游戏难度设置方块下降速度
    updateTickInterval();

    // 根据m_startLine来更新初始行数
    generateInitialRows();

    // 启动游戏定时器，驱动方块自动下落
    m_tickTimer.start();
}

void GameManager::finishGame()
{
    if (m_gameOver || m_resetting)
        return;

    m_gameOver = true;

    if (m_score > m_highScore) {
        m_highScore = m_score;
        emit highScoreChanged();
    }

    playSound(m_gameOverSound);
    resetGame();
}

void GameManager::onTick()
{
    if (!canControlPiece())
        return;

    if (!tryMovePiece(0, 1))
        lockPiece();
}

void GameManager::finishLockPiece()
{
    // 消除完整的行并记录消除的行数
    const int clearedLines = m_board.removeFullLines();
    if (clearedLines > 0) playSound(m_clearSound);
    m_clearedLines += clearedLines;
    emit clearedLinesChanged();

    updateScore(clearedLines);

    // 更新当前等级（每消20行提升一级）
    int level = std::min(m_startLevel + m_clearedLines / 20, MaxLevel);
    if (level != m_level) {
        m_level = level;
        emit levelChanged();
    }
    updateTickInterval();

    m_pieceLocked = false;

    // 生成方块
    if (!spawnPiece()) {
        finishGame();
        return;
    }

    refreshCells();

    if (m_running && !m_paused && !m_gameOver) m_tickTimer.start();
}
