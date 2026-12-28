/// The words under the ring and in the message when a session ends. Our own lines are signed Pomo.
struct Quote: Equatable {
    let text: String
    var author = "Pomo"

    /// A random line that suits the moment, never the same one twice in a row.
    static func random(focus: Bool, after last: Quote?) -> Quote {
        let choices = (focus ? working : resting).filter { $0 != last }
        return choices.randomElement() ?? Quote(text: "You've got this.")
    }

    static let working = [
        Quote(text: "You've got this."),
        Quote(text: "One thing at a time."),
        Quote(text: "Just this round. That's all."),
        Quote(text: "Progress, not perfection."),
        Quote(text: "Start small. Starting is the hard part."),
        Quote(text: "Slow is fine. Stopping is fine too. Just come back."),
        Quote(text: "You've done hard things before."),
        Quote(text: "Future you says thanks."),
        Quote(text: "Showing up counts. You're here."),
        Quote(text: "Lost focus? No problem. Pick it up again."),
        Quote(text: "A messy first try beats a perfect plan."),
        Quote(text: "Your best today is enough."),
        Quote(text: "You don't need to feel ready. Just begin."),
        Quote(text: "Make it exist first. Make it good later."),
        Quote(text: "Small steps still move you forward."),
        Quote(text: "You are more capable than you feel right now."),
        Quote(text: "One good round can turn the day around."),
        Quote(text: "Do the next right thing."),
        Quote(text: "Hard doesn't mean wrong. Keep going."),
        Quote(text: "You only have to do this minute."),
        Quote(text: "Be patient with yourself. You're building something."),
        Quote(text: "Nobody sees this part. It still counts."),
        Quote(text: "The work gets lighter once you start."),
        Quote(text: "You're allowed to find this difficult."),
        Quote(text: "Done is a beautiful word."),
        Quote(text: "Trust the hours you've already put in."),
        Quote(text: "Quiet effort adds up."),
        Quote(text: "Let it be simple."),
        Quote(text: "You can be tired and still be proud."),
        Quote(text: "Every expert was once stuck right here."),
        Quote(text: "Keep the promise you made to yourself."),
        Quote(text: "Today's effort is tomorrow's head start."),
        Quote(text: "Your pace is the right pace."),
        Quote(text: "Close the extra tabs. Open your mind."),
        Quote(text: "You don't have to finish it. Just move it."),
        Quote(text: "Confusion is what learning feels like."),
        Quote(text: "Give it one honest try."),
        Quote(text: "Mistakes mean you're doing the work."),
        Quote(text: "You've survived every hard day so far."),
        Quote(text: "Breathe in. Shoulders down. Begin."),
        Quote(text: "The page won't stay blank for long."),
        Quote(text: "Choose one thing and give it your whole attention."),
        Quote(text: "A little every day beats a lot someday."),
        Quote(text: "You're closer than you were yesterday."),
        Quote(text: "Stuck? Make the problem smaller."),
        Quote(text: "What you're doing matters."),
        Quote(text: "Be curious. The answer is in there."),
        Quote(text: "Momentum is made, not found."),
        Quote(text: "You don't need motivation. You need five minutes."),
        Quote(text: "Ask for help when you need it. That's strength."),
        Quote(text: "Restarting is a skill, and you're good at it."),
        Quote(text: "Good work takes the time it takes."),
        Quote(text: "Leave perfect for later."),
        Quote(text: "You belong in the room you're working toward."),
        Quote(text: "This is you, keeping your word."),
        Quote(text: "Let the phone wait. This is your time."),
        Quote(text: "Bad days count double when you show up."),
        Quote(text: "There's no rush. There's only the next step."),
        Quote(text: "You're not behind. You're on your way."),
        Quote(text: "Believe in the version of you who started this."),
        Quote(text: "Doubt is loud. Work is quiet. Choose quiet."),
        Quote(text: "One line. One idea. One step."),
        Quote(text: "Your effort is never wasted."),
        Quote(text: "You make hard things look possible."),
        Quote(text: "Keep going. Someone is rooting for you."),
        Quote(text: "The finish line is built from rounds like this."),
        Quote(text: "Be kind to yourself and keep moving."),
        Quote(text: "Focus is a gift you give yourself."),
        Quote(text: "You're stronger than the urge to quit."),
        Quote(text: "Win this round. The rest can wait."),

        Quote(text: "A journey of a thousand miles begins with a single step.", author: "Laozi"), // Tao Te Ching, 64
        Quote(text: "What stands in the way becomes the way.", author: "Marcus Aurelius"), // Meditations, book 5
        Quote(text: "Confine yourself to the present.", author: "Marcus Aurelius"), // Meditations, book 7
        Quote(text: "We suffer more often in imagination than in reality.", author: "Seneca"), // Letters, 13
        Quote(text: "Begin at once to live.", author: "Seneca"), // Letters, 101
        Quote(text: "No great thing is created suddenly.", author: "Epictetus"), // Discourses, book 1
        Quote(text: "They can because they think they can.", author: "Virgil"), // Aeneid, book 5
        Quote(text: "Dare to be wise. Begin.", author: "Horace"), // Epistles, book 1
        Quote(text: "Dripping water hollows out stone.", author: "Ovid"), // Letters from the Black Sea, book 4
        Quote(text: "Drop by drop is the water pot filled.", author: "The Dhammapada"), // verse 122
        Quote(text: "Slow and steady wins the race.", author: "Aesop"), // The Tortoise and the Hare
        Quote(text: "Things won are done; joy's soul lies in the doing.", author: "William Shakespeare"), // Troilus and Cressida
        Quote(text: "Great works are performed not by strength, but by perseverance.", author: "Samuel Johnson"), // Rasselas
        Quote(text: "Well done is better than well said.", author: "Benjamin Franklin"), // Poor Richard's Almanack
        Quote(text: "Little strokes fell great oaks.", author: "Benjamin Franklin"), // Poor Richard's Almanack
        Quote(text: "Nothing great was ever achieved without enthusiasm.", author: "Ralph Waldo Emerson"), // Circles
        Quote(text: "Learn to labor and to wait.", author: "Henry Wadsworth Longfellow"), // A Psalm of Life
        Quote(text: "Let us, then, be up and doing, with a heart for any fate.", author: "Henry Wadsworth Longfellow"), // A Psalm of Life
        Quote(text: "To strive, to seek, to find, and not to yield.", author: "Alfred, Lord Tennyson"), // Ulysses
        Quote(text: "I am the master of my fate, I am the captain of my soul.", author: "W. E. Henley"), // Invictus
        Quote(text: "I am large, I contain multitudes.", author: "Walt Whitman"), // Song of Myself
        Quote(text: "I dwell in possibility.", author: "Emily Dickinson"), // I dwell in Possibility
        Quote(text: "The best way out is always through.", author: "Robert Frost"), // A Servant to Servants
        Quote(text: "Great things are done by a series of small things brought together.", author: "Vincent van Gogh"), // letter to Theo, 1882
        Quote(text: "Chance favors only the prepared mind.", author: "Louis Pasteur"), // lecture in Lille, 1854
        Quote(text: "Fortune favors the bold.", author: "Virgil"), // Aeneid, book 10
        Quote(text: "Far better it is to dare mighty things.", author: "Theodore Roosevelt"), // The Strenuous Life
        Quote(text: "The only thing we have to fear is fear itself.", author: "Franklin D. Roosevelt"), // first inaugural address
        Quote(text: "Fall seven times, stand up eight.", author: "Japanese proverb"),
        Quote(text: "Well begun is half done.", author: "Greek proverb"),
    ]

    static let resting = [
        Quote(text: "Nice work. You earned this."),
        Quote(text: "Stand up, stretch, breathe."),
        Quote(text: "Look at something far away."),
        Quote(text: "Get some water. The work can wait."),
        Quote(text: "Drop your shoulders. Unclench your jaw."),
        Quote(text: "Resting is part of the work."),
        Quote(text: "Be proud of that one."),
        Quote(text: "Step away. Good ideas like a walk."),
        Quote(text: "That round is done. Let it go."),
        Quote(text: "You did what you said you'd do."),
        Quote(text: "Rest your eyes for a minute."),
        Quote(text: "Roll your neck, slowly."),
        Quote(text: "Take three slow breaths."),
        Quote(text: "Go find a window."),
        Quote(text: "Nothing needs you right now."),
        Quote(text: "Shake out your hands."),
        Quote(text: "Well done. Really."),
        Quote(text: "Your brain is still sorting it out. Let it."),
        Quote(text: "Walk to another room and back."),
        Quote(text: "Put the kettle on."),
        Quote(text: "You're doing better than you think."),
        Quote(text: "Pauses make the music."),
        Quote(text: "Let your mind wander. It knows the way back."),
        Quote(text: "Leave the screen. It'll be here."),
        Quote(text: "A short rest now saves a long one later."),
        Quote(text: "Stretch your back. It's been holding you up."),
        Quote(text: "Enjoy this. No guilt allowed."),
        Quote(text: "One more round behind you."),
        Quote(text: "Say something kind to yourself."),
        Quote(text: "Feel your feet on the floor."),
        Quote(text: "The hard part is over for now."),
        Quote(text: "Blink a few times. Look up."),
        Quote(text: "Breathe out longer than you breathe in."),
        Quote(text: "Even the tide goes out."),
        Quote(text: "You're not a machine. Good."),
        Quote(text: "Refill your glass, then yourself."),
        Quote(text: "Rest is how the effort sticks."),
        Quote(text: "Step outside if you can."),
        Quote(text: "Open a window. Let some air in."),
        Quote(text: "You gave it your attention. That's a lot."),
        Quote(text: "Let the last problem stay where it is."),
        Quote(text: "Smile. You finished something."),
        Quote(text: "Do nothing, on purpose."),
        Quote(text: "Small wins deserve small breaks."),
        Quote(text: "Your shoulders are up again, aren't they?"),
        Quote(text: "Have a snack. You've earned it."),
        Quote(text: "Listen to one song you love."),
        Quote(text: "Five quiet minutes can change an afternoon."),
        Quote(text: "Good effort. Now soften."),
        Quote(text: "Close your eyes for a moment."),
        Quote(text: "You can't pour from an empty cup."),
        Quote(text: "Tired is a signal, not a failure."),
        Quote(text: "The next round will be better for this."),
        Quote(text: "Fields need rest between harvests."),
        Quote(text: "Stand tall. Reach for the ceiling."),
        Quote(text: "Think of one thing that went well."),
        Quote(text: "Be here for a minute, not there."),
        Quote(text: "You kept going. That deserves a pause."),
        Quote(text: "Move a little. Your body will thank you."),
        Quote(text: "Put the phone down too."),
        Quote(text: "Not every minute has to be useful."),
        Quote(text: "Slow down. You're allowed."),
        Quote(text: "Wiggle your toes. Yes, really."),
        Quote(text: "Text someone who makes you laugh."),
        Quote(text: "Look how far you've come today."),
        Quote(text: "Water, air, light. Pick one."),
        Quote(text: "Let your eyes rest on something green."),
        Quote(text: "Take the long way to the kitchen."),
        Quote(text: "Quiet is good for you."),
        Quote(text: "You don't have to earn rest, but you did."),
        Quote(text: "Come back when it's time, not before."),
        Quote(text: "Unwind. The clock is watching for you."),
        Quote(text: "Loosen your grip on the day."),
        Quote(text: "Your work is better because you stop."),
        Quote(text: "Gentle now. There's more of you to look after."),
        Quote(text: "Warm drink, deep breath, clear head."),
        Quote(text: "Nobody does great work exhausted."),
        Quote(text: "Let that one sink in. Good job."),
        Quote(text: "Rest like you mean it."),
        Quote(text: "Give your wrists a break."),
        Quote(text: "You showed up. Now switch off."),
        Quote(text: "Breathe. You're right where you should be."),
        Quote(text: "The best part of the climb is the view. Look."),
        Quote(text: "Everything can wait a few minutes."),
        Quote(text: "Thank yourself for that round."),

        Quote(text: "Rest is not idleness.", author: "John Lubbock"), // The Use of Life
        Quote(text: "Adopt the pace of nature: her secret is patience.", author: "Ralph Waldo Emerson"), // Education
        Quote(text: "Beauty is its own excuse for being.", author: "Ralph Waldo Emerson"), // The Rhodora
        Quote(text: "The mind must be given relaxation.", author: "Seneca"), // On Tranquility of Mind
        Quote(text: "The sun is new each day.", author: "Heraclitus"), // fragment 6
        Quote(text: "All shall be well.", author: "Julian of Norwich"), // Revelations of Divine Love
        Quote(text: "I loafe and invite my soul.", author: "Walt Whitman"), // Song of Myself
        Quote(text: "Hope is the thing with feathers.", author: "Emily Dickinson"), // poem of the same name
        Quote(text: "The poetry of earth is never dead.", author: "John Keats"), // On the Grasshopper and Cricket
        Quote(text: "A thing of beauty is a joy for ever.", author: "John Keats"), // Endymion
        Quote(text: "Peace comes dropping slow.", author: "W. B. Yeats"), // The Lake Isle of Innisfree
        Quote(text: "Let Nature be your teacher.", author: "William Wordsworth"), // The Tables Turned
        Quote(text: "In every walk with nature one receives far more than he seeks.", author: "John Muir"), // Steep Trails
        Quote(text: "What is this life if, full of care, we have no time to stand and stare?", author: "W. H. Davies"), // Leisure
        Quote(text: "This too shall pass.", author: "Persian proverb"),
    ]
}
