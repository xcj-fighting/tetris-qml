#ifndef GAMEMANAGER_H
#define GAMEMANAGER_H

#include <QObject>
#include <QTimer>
#include <QVariant>
#include <QRandomGenerator>
#include <QSoundEffect>

#include "Piece.h"
#include "Board.h"

class GameManager : public QObject
{
    Q_OBJECT

    Q_PROPERTY(bool idle READ idle NOTIFY idleChanged FINAL)

    Q_PROPERTY(int score READ score NOTIFY scoreChanged)
    Q_PROPERTY(int clearedLines READ clearedLines NOTIFY clearedLinesChanged)
    Q_PROPERTY(int highScore READ highScore NOTIFY highScoreChanged)
    Q_PROPERTY(int startLines READ startLines NOTIFY startLinesChanged)
    Q_PROPERTY(int level READ level NOTIFY levelChanged)
    Q_PROPERTY(int nextType READ nextType NOTIFY nextTypeChanged)
    Q_PROPERTY(bool paused READ paused NOTIFY pausedChanged)
    Q_PROPERTY(bool soundEnabled READ soundEnabled NOTIFY soundEnabledChanged FINAL)
    Q_PROPERTY(QVariantList cells READ cells NOTIFY cellsChanged)
public:
    GameManager();

    bool idle() const;
    int score() const;
    int clearedLines() const;
    int level() const;
    int nextType() const;
    bool paused() const;
    bool soundEnabled() const;

    QVariantList cells() const;

    Q_INVOKABLE void togglePause();         // 切换游戏暂停与继续状态
    Q_INVOKABLE void toggleSound();         // 切换游戏音效的开启与关闭状态
    Q_INVOKABLE void resetGame();           // 播放重置动画并重新初始化游戏

    Q_INVOKABLE void drop();                // 未开局时开始游戏，否则使当前方块直接落到底部
    Q_INVOKABLE void rotateCW();            // 顺时针旋转当前方块
    Q_INVOKABLE void moveLeft();            // 当前方块向左移动一格
    Q_INVOKABLE void moveRight();           // 当前方块向右移动一格
    Q_INVOKABLE void moveDown();            // 当前方块向下移动一格

    Q_INVOKABLE void increaseStartLines();  // 增加初始行数
    Q_INVOKABLE void decreaseStartLines();  // 减少初始行数
    Q_INVOKABLE void increaseLevel();       // 提高等级
    Q_INVOKABLE void decreaseLevel();       // 降低等级


    int highScore() const;

    int startLines() const;

private:
    void init();

    void initSounds();
    void playSound(QSoundEffect &sound);

    void advanceResetAnimation();               // 推进重置动画，每次调用更新一行动画状态

    Piece createRandomPiece();

    int flattenIndex(int row, int col);
    void refreshCells();
    bool canPlacePiece(Piece piece) const;
    bool canControlPiece();
    bool tryMovePiece(int dx, int dy);
    void lockPiece();

    void updateTickInterval();
    void updateScore(int clearedLines);
    bool spawnPiece();

    void generateInitialRows();

    void startGame();
    void finishGame();

signals:
    void idleChanged();

    void clearedLinesChanged();
    void cellsChanged();
    void highScoreChanged();
    void startLinesChanged();
    void scoreChanged();
    void levelChanged();
    void nextTypeChanged();

    void soundEnabledChanged();

    void pausedChanged();

private slots:
    void onTick();
    void finishLockPiece();

private:
    static constexpr int MaxLevel = 6;
    static constexpr int MaxStartLines = 10;
    static constexpr int LinesPerLevel = 20;
    static constexpr std::array<int, MaxLevel> TickIntervalsMs{
        800, 650, 500, 370, 250, 160
    };

    Piece m_piece;
    Piece m_nextPiece;
    Board m_board;
    QRandomGenerator m_randomGenerator{QRandomGenerator::securelySeeded()};

    int m_score{0};
    int m_clearedLines{0};
    int m_level{1};
    int m_startLevel{1};    // 玩家开局等级
    int m_nextType{0};
    bool m_paused{false};
    bool m_soundEnabled{true};
    QVariantList m_cells;

    QTimer m_lockTimer;
    QTimer m_tickTimer;
    int m_tickInterval{800};

    bool m_running{false};
    bool m_gameOver{false};
    bool m_pieceLocked{false};

    QTimer m_resetTimer;
    bool m_resetting{false};
    int m_resetSteps{0};
    int m_highScore{0};
    int m_startLines{0};

    std::vector<int> speeds;

    QSoundEffect m_moveSound;
    QSoundEffect m_rotateSound;
    QSoundEffect m_dropSound;
    QSoundEffect m_clearSound;
    QSoundEffect m_startSound;
    QSoundEffect m_gameOverSound;
};

#endif // GAMEMANAGER_H
