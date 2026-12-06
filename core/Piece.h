#ifndef PIECE_H
#define PIECE_H

#include <array>
#include <vector>


class Piece
{
    struct Cell
    {
        int row;
        int col;
    };

public:
    Piece();
    Piece(int type, int rotation, int col, int row);
    int type() const;
    std::array<Cell, 4> cells() const;
    void moveBy(int dx, int dy);
    void rotateCW();

private:
    static const std::array<std::array<std::array<Cell, 4>, 4>, 8> s_shapes;

    int m_type{0};
    int m_rotation{0};
    int m_x{0};
    int m_y{0};
};

#endif // PIECE_H
