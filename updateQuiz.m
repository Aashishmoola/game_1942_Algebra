function game = updateQuiz(game, in, cfg)
% UPDATEQUIZ  Ask a question, run its timer, grade the answer, apply it.
%
% INPUT
%   - game : struct, state before this frame   (see state.txt section 2)
%   - in   : struct, this frame's input        (see state.txt section 3)
%   - cfg  : struct of constants               (see state.txt section 1)
%
% OUTPUT
%   - game : the same struct with game.quiz advanced, and with whatever
%            the answer changed: player.col, player.penalty, player.shield,
%            a new bullet, score, band
%
% WHAT THIS FILE MAY NOT DO
%   - No drawing. drawPanel renders game.quiz; this file only fills it in.
%   - No change to game.state.
%
% LOGIC
%   1. No question up (game.quiz.active false)
%      - Start one: pick the mechanic by rotation, 'move' -> 'shield' ->
%        'fire' in a fixed cycle, so the player learns what each type does
%        before the order is randomised at higher bands.
%      - Call the local makeQuestion for the current band.
%      - timeLeft = timeTotal = a timer that starts at cfg.TIME_START and
%        tightens by band, never below cfg.TIME_FLOOR. Generous first,
%        tighter only once a band is mastered.
%   2. Question up, no answer yet
%      - Tick the timer down once every cfg.CADENCE.tick frames, using
%        mod(game.frameCount, cfg.CADENCE.tick) == 0. No separate timer.
%      - timeLeft <= 0 counts as a miss, with the same consequences as a
%        wrong answer.
%   3. An answer arrives (in.choice is 1, 2 or 3)
%      - De-bounce: ignore a repeat of the same key while it is held.
%      - Correct   -> score up, missStreak = 0, qInBand + 1, apply the
%                     good outcome of the mechanic.
%      - Incorrect -> missStreak + 1, apply the bad outcome, set
%                     game.message to the worked solution and show it.
%      - Apply the mechanic (see applyAnswer below), then set
%        quiz.active = false so the next frame asks a new one.
%   4. Band progress
%      - qInBand reaching cfg.BAND_LEN clears the band: band + 1,
%        qInBand = 0, message = the mastery line, timer tightens, and the
%        enemy fire rate goes up (set the value, do not spawn here).
%   5. Soft review
%      - missStreak reaching cfg.MISS_REVIEW shows the worked example for
%        longer and re-asks an easier question of the SAME skill.
%      - Never penalise the player for having triggered it.
%
% CONSTRAINTS
%   - Random values every time, so answers cannot be memorised.
%   - The option-to-lane mapping is reshuffled every question, so the
%     correct answer does not sit in a predictable lane and elimination
%     cannot replace algebra.

% TODO: implement
end


function q = makeQuestion(band, cfg)
% MAKEQUESTION  Build one question for a concept band.
%
% INPUT
%   - band : double, 1 and up
%   - cfg  : struct of constants
%
% OUTPUT
%   - q : struct with .prompt .options .answer .solution
%         (the fields of game.quiz that describe the question itself)
%
% LOGIC
%   - band 1 : one-step,  X PLUS A EQUALS B
%   - band 2 : two-step,  A X PLUS B EQUALS C
%   - band 3 : fractions, X OVER A EQUALS B
%   - band 4+: vary the FORM, not only the numbers - parentheses, negative
%     coefficients, variables on both sides, a short word problem phrased
%     as the captain's orders. Same structure every time is what makes
%     random values still feel samey.
%   - Pick the answer first, then generate two distractors that are
%     plausible: the sign-error answer and the forgot-to-divide answer
%     beat two random numbers, because they tell you what went wrong.
%   - Shuffle the three options and record which index is correct.
%   - Build .solution as the worked steps, one short line.
%
% CONSTRAINTS
%   - The sprite font has no + - = / characters, so prompts are spelled
%     in words for now: 'PLUS', 'MINUS', 'EQUALS', 'OVER'. If four glyphs
%     are added to the sheet, only this function and drawText change.

% TODO: implement
end


function game = applyAnswer(game, correct, cfg)
% APPLYANSWER  Turn a graded answer into a change in the world.
%
% INPUT
%   - game    : struct
%   - correct : logical, whether the player answered correctly
%   - cfg     : struct of constants
%
% OUTPUT
%   - game : the same struct with the mechanic in game.quiz.mechanic applied
%
% LOGIC
%   - 'move'   correct : move the plane to a column with no incoming bullet
%              wrong   : move it to a column that may be unsafe AND set
%                        player.penalty, the movement delay that stands in
%                        for the acceleration penalty under the grid decision
%   - 'shield' correct : shield + 1, capped at cfg.MAX_SHIELD
%              wrong   : shield - 1, floored at 0
%   - 'fire'   correct : spawn a strong player bullet aimed at the nearest
%                        enemy, or at the boss when one is alive
%              wrong   : nothing fires; the shot is wasted
%
% CONSTRAINTS
%   - Lab 1 Part 8 needs at least two of the three wired up. Build 'move'
%     and 'shield' first; 'fire' is the third.
%   - This function writes the world, so it belongs to the logic layer and
%     must not draw anything to show what happened. Set game.message and
%     let drawPanel show it.

% TODO: implement
end
