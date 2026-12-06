#include "Board.h"

Board::Board() {}

int Board::cell(int row, int col) const
{
    if (row >= 0 && row < Rows && col >= 0 && col < Cols) return m_cells[row][col];
    return -1;
}

void Board::setCell(int row, int col, int val)
{
    if (row >= 0 && row < Rows && col >= 0 && col < Cols) {
        m_cells[row][col] = val;
    }
}

void Board::reset()
{
    for (int row=0;row < Board::Rows;row++) {
        for (int col=0;col < Board::Cols;col++) {
            m_cells[row][col] = 0;
        }
    }
}

int Board::removeFullLines()
{
    int removedLines = 0;

    for (int row = Board::Rows-1;row >= 0;row--) {
        bool isFull = true;
        for (int col = 0;col < Board::Cols;col++) {
            if (m_cells[row][col] == 0) {
                isFull = false;
                break;
            }
        }

        if (isFull) {
            // 将满行上方的内容整体向下移动一行
            for (int moveRow = row;moveRow >= 1;moveRow--) {
                for (int col = 0;col < Board::Cols;col++) {
                    m_cells[moveRow][col] = m_cells[moveRow-1][col];
                }
            }

            // 下移后清空棋盘最顶部
            for (int col = 0;col < Board::Cols;col++) {
                m_cells[0][col] = 0;
            }

            row++;

            removedLines++;
        }
    }

    return removedLines;
}
