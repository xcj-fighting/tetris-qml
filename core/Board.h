#ifndef BOARD_H
#define BOARD_H

class Board
{
public:
    static constexpr int Rows = 20;
    static constexpr int Cols = 10;

    Board();

    int cell(int row, int col) const;
    void setCell(int row, int col, int val);
    void reset();

    int removeFullLines();

private:
    int m_cells[Rows][Cols]{};      // 所有元素初始化为0
};

#endif // BOARD_H
