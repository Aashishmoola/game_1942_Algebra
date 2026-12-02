function grid = drawText(grid, row, col, str, cfg)
% DRAWTEXT  Stamp a character string into a sprite grid.
%
% INPUT
%   - grid : the grid to write into (bg or fg)
%   - row  : double, the row to write on
%   - col  : double, the column the first character starts at
%   - str  : char array; lower case is upper-cased, the sheet has no
%            lower-case glyphs
%   - cfg  : struct of constants (cfg.FONT holds the sprite ids)
%
% OUTPUT
%   - grid : the same grid with one tile written per character
%
% LOGIC
%   - Upper-case the string first.
%   - Map each character to a sprite id:
%         '0'-'9'  ->  cfg.FONT.digit0 + (ch - '0')
%         'A'-'M'  ->  cfg.FONT.alphaA + (ch - 'A')
%         'N'-'Z'  ->  cfg.FONT.alphaN + (ch - 'N')
%         ':'      ->  cfg.FONT.colon
%         '.'      ->  cfg.FONT.dot
%         '%'      ->  cfg.FONT.pct
%         '!'      ->  cfg.FONT.bang
%         '?'      ->  cfg.FONT.quest
%         'x'      ->  cfg.FONT.cross   (the multiplication glyph)
%         ' '      ->  cfg.FONT.space
%   - The letters are in TWO runs because the sheet wraps: A to M on one
%     sheet row, N to Z on the next. That is the only awkward part.
%   - Anything unmapped becomes a space rather than an error. A missing
%     glyph should look wrong, not stop the game mid-frame.
%   - Clip at the grid edge: stop writing rather than erroring when the
%     string runs past the last column.
%
% CONSTRAINTS
%   - There is no +, -, = or / anywhere in retro_pack.png. Until four
%     glyphs are added to a copy of the sheet, equations are spelled in
%     words: 'PLUS', 'MINUS', 'EQUALS', 'OVER'. When the glyphs exist,
%     this function and makeQuestion in updateQuiz.m are the only two
%     places that change.
%
% USED BY
%   - drawPanel.m for the HUD, the question and every screen

% TODO: implement
end
