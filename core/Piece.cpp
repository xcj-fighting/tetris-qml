#include "Piece.h"

const std::array<std::array<std::array<Piece::Cell, 4>, 4>, 8> Piece::s_shapes = {
    // 占位
    std::array<std::array<Cell, 4>, 4>{},

    /*  ■■■■  */
    std::array<std::array<Piece::Cell, 4>, 4>{
        std::array<Cell, 4>{ Cell{0, 0}, Cell{0, 1}, Cell{0, 2}, Cell{0, 3} },
        std::array<Cell, 4>{ Cell{0, 0}, Cell{1, 0}, Cell{2, 0}, Cell{3, 0} },
        std::array<Cell, 4>{ Cell{0, 0}, Cell{0, 1}, Cell{0, 2}, Cell{0, 3} },
        std::array<Cell, 4>{ Cell{0, 0}, Cell{1, 0}, Cell{2, 0}, Cell{3, 0} }
    },

    /*
        ■■
        ■■
    */
    std::array<std::array<Piece::Cell, 4>, 4>{
        std::array<Cell, 4>{ Cell{0, 0}, Cell{0, 1}, Cell{1, 0}, Cell{1, 1} },
        std::array<Cell, 4>{ Cell{0, 0}, Cell{0, 1}, Cell{1, 0}, Cell{1, 1} },
        std::array<Cell, 4>{ Cell{0, 0}, Cell{0, 1}, Cell{1, 0}, Cell{1, 1} },
        std::array<Cell, 4>{ Cell{0, 0}, Cell{0, 1}, Cell{1, 0}, Cell{1, 1} }
    },

    /*
        ■
       ■■■
    */
    std::array<std::array<Piece::Cell, 4>, 4>{
        std::array<Cell, 4>{ Cell{0, 1}, Cell{1, 0}, Cell{1, 1}, Cell{1, 2} },
        std::array<Cell, 4>{ Cell{0, 0}, Cell{1, 0}, Cell{1, 1}, Cell{2, 0} },
        std::array<Cell, 4>{ Cell{0, 0}, Cell{0, 1}, Cell{0, 2}, Cell{1, 1} },
        std::array<Cell, 4>{ Cell{0, 1}, Cell{1, 0}, Cell{1, 1}, Cell{2, 1} }
    },

    /*
        ■■
       ■■
    */
    std::array<std::array<Cell, 4>, 4>{
        std::array<Cell, 4>{ Cell{0, 1}, Cell{0, 2}, Cell{1, 0}, Cell{1, 1} },
        std::array<Cell, 4>{ Cell{0, 0}, Cell{1, 0}, Cell{1, 1}, Cell{2, 1} },
        std::array<Cell, 4>{ Cell{0, 1}, Cell{0, 2}, Cell{1, 0}, Cell{1, 1} },
        std::array<Cell, 4>{ Cell{0, 0}, Cell{1, 0}, Cell{1, 1}, Cell{2, 1} }
    },

    /*
       ■■
        ■■
    */
    std::array<std::array<Cell, 4>, 4>{
        std::array<Cell, 4>{ Cell{0, 0}, Cell{0, 1}, Cell{1, 1}, Cell{1, 2} },
        std::array<Cell, 4>{ Cell{0, 1}, Cell{1, 0}, Cell{1, 1}, Cell{2, 0} },
        std::array<Cell, 4>{ Cell{0, 0}, Cell{0, 1}, Cell{1, 1}, Cell{1, 2} },
        std::array<Cell, 4>{ Cell{0, 1}, Cell{1, 0}, Cell{1, 1}, Cell{2, 0} }
    },

    /*
         ■
       ■■■
    */
    std::array<std::array<Cell, 4>, 4>{
        std::array<Cell, 4>{ Cell{0, 2}, Cell{1, 0}, Cell{1, 1}, Cell{1, 2} },
        std::array<Cell, 4>{ Cell{0, 0}, Cell{1, 0}, Cell{2, 0}, Cell{2, 1} },
        std::array<Cell, 4>{ Cell{0, 0}, Cell{0, 1}, Cell{0, 2}, Cell{1, 0} },
        std::array<Cell, 4>{ Cell{0, 0}, Cell{0, 1}, Cell{1, 1}, Cell{2, 1} }
    },

    /*
       ■
       ■■■
    */
    std::array<std::array<Cell, 4>, 4>{
        std::array<Cell, 4>{ Cell{0, 0}, Cell{1, 0}, Cell{1, 1}, Cell{1, 2} },
        std::array<Cell, 4>{ Cell{0, 0}, Cell{0, 1}, Cell{1, 0}, Cell{2, 0} },
        std::array<Cell, 4>{ Cell{0, 0}, Cell{0, 1}, Cell{0, 2}, Cell{1, 2} },
        std::array<Cell, 4>{ Cell{0, 1}, Cell{1, 1}, Cell{2, 0}, Cell{2, 1} }
    }
};

Piece::Piece() {}

Piece::Piece(int type, int rotation, int col, int row)
    : m_type(type)
    , m_rotation(rotation)
    , m_x(col)
    , m_y(row)
{

}

int Piece::type() const
{
    return m_type;
}

std::array<Piece::Cell, 4> Piece::cells() const
{
    auto cells = s_shapes[m_type][m_rotation];

    for (auto &cell : cells) {
        cell.row += m_y;
        cell.col += m_x;
    }

    return cells;
}

void Piece::moveBy(int dx, int dy)
{
    m_x += dx;
    m_y += dy;
}

void Piece::rotateCW()
{
    int rowOffset = 0;
    int colOffset = 0;

    if (m_type == 1) {
        // I方块
        if (m_rotation == 0 || m_rotation == 2) {
            rowOffset = -1;
            colOffset = 1;
        } else {
            rowOffset = 1;
            colOffset = -1;
        }
    } else if (m_type == 3) {
        // T方块
        switch (m_rotation) {
        case 0:
            break;

        case 1:
            rowOffset = 1;
            break;

        case 2:
            rowOffset = -1;
            colOffset = 1;
            break;

        case 3:
            colOffset = -1;
            break;
        }
    }

    m_y += rowOffset;
    m_x += colOffset;
    m_rotation = (m_rotation + 1) % 4;
}
