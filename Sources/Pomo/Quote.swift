/// The words under the ring and in the message when a session ends. Our own lines are signed Pomo.
struct Quote: Equatable {
    let emoji: String
    let text: String
    var author = "Pomo"

    /// A random line that suits the moment, never the same one twice in a row.
    static func random(focus: Bool, after last: Quote?) -> Quote {
        let choices = (focus ? working : resting).filter { $0 != last }
        return choices.randomElement() ?? Quote(emoji: "💪", text: "You've got this.")
    }

    static let working = [
        Quote(emoji: "💪", text: "You've got this."),
        Quote(emoji: "🎯", text: "One thing at a time."),
        Quote(emoji: "⏳", text: "Just this round. That's all."),
        Quote(emoji: "📈", text: "Progress, not perfection."),
        Quote(emoji: "🌱", text: "Start small. Starting is the hard part."),
        Quote(emoji: "🐢", text: "Slow is fine. Stopping is fine too. Just come back."),
        Quote(emoji: "🏔️", text: "You've done hard things before."),
        Quote(emoji: "🙌", text: "Future you says thanks."),
        Quote(emoji: "✅", text: "Showing up counts. You're here."),
        Quote(emoji: "🔄", text: "Lost focus? No problem. Pick it up again."),
        Quote(emoji: "🎨", text: "A messy first try beats a perfect plan."),
        Quote(emoji: "💛", text: "Your best today is enough."),
        Quote(emoji: "🚀", text: "You don't need to feel ready. Just begin."),
        Quote(emoji: "🛠️", text: "Make it exist first. Make it good later."),
        Quote(emoji: "👣", text: "Small steps still move you forward."),
        Quote(emoji: "⚡️", text: "You are more capable than you feel right now."),
        Quote(emoji: "☀️", text: "One good round can turn the day around."),
        Quote(emoji: "🧭", text: "Do the next right thing."),
        Quote(emoji: "🔥", text: "Hard doesn't mean wrong. Keep going."),
        Quote(emoji: "⏱️", text: "You only have to do this minute."),
        Quote(emoji: "🧱", text: "Be patient with yourself. You're building something."),
        Quote(emoji: "🌙", text: "Nobody sees this part. It still counts."),
        Quote(emoji: "🎈", text: "The work gets lighter once you start."),
        Quote(emoji: "🤝", text: "You're allowed to find this difficult."),
        Quote(emoji: "🏁", text: "Done is a beautiful word."),
        Quote(emoji: "⌛️", text: "Trust the hours you've already put in."),
        Quote(emoji: "🪙", text: "Quiet effort adds up."),
        Quote(emoji: "🍃", text: "Let it be simple."),
        Quote(emoji: "🥹", text: "You can be tired and still be proud."),
        Quote(emoji: "🎓", text: "Every expert was once stuck right here."),
        Quote(emoji: "🫶", text: "Keep the promise you made to yourself."),
        Quote(emoji: "🌅", text: "Today's effort is tomorrow's head start."),
        Quote(emoji: "🚶", text: "Your pace is the right pace."),
        Quote(emoji: "🧠", text: "Close the extra tabs. Open your mind."),
        Quote(emoji: "👉", text: "You don't have to finish it. Just move it."),
        Quote(emoji: "💡", text: "Confusion is what learning feels like."),
        Quote(emoji: "🎲", text: "Give it one honest try."),
        Quote(emoji: "✏️", text: "Mistakes mean you're doing the work."),
        Quote(emoji: "🛡️", text: "You've survived every hard day so far."),
        Quote(emoji: "🌬️", text: "Breathe in. Shoulders down. Begin."),
        Quote(emoji: "📝", text: "The page won't stay blank for long."),
        Quote(emoji: "🔍", text: "Choose one thing and give it your whole attention."),
        Quote(emoji: "💧", text: "A little every day beats a lot someday."),
        Quote(emoji: "📍", text: "You're closer than you were yesterday."),
        Quote(emoji: "🧩", text: "Stuck? Make the problem smaller."),
        Quote(emoji: "⭐️", text: "What you're doing matters."),
        Quote(emoji: "🔎", text: "Be curious. The answer is in there."),
        Quote(emoji: "🚲", text: "Momentum is made, not found."),
        Quote(emoji: "🕔", text: "You don't need motivation. You need five minutes."),
        Quote(emoji: "🙋", text: "Ask for help when you need it. That's strength."),
        Quote(emoji: "🔁", text: "Restarting is a skill, and you're good at it."),
        Quote(emoji: "🍞", text: "Good work takes the time it takes."),
        Quote(emoji: "🗓️", text: "Leave perfect for later."),
        Quote(emoji: "🚪", text: "You belong in the room you're working toward."),
        Quote(emoji: "📜", text: "This is you, keeping your word."),
        Quote(emoji: "📵", text: "Let the phone wait. This is your time."),
        Quote(emoji: "✌️", text: "Bad days count double when you show up."),
        Quote(emoji: "🐌", text: "There's no rush. There's only the next step."),
        Quote(emoji: "🛤️", text: "You're not behind. You're on your way."),
        Quote(emoji: "🌟", text: "Believe in the version of you who started this."),
        Quote(emoji: "🤫", text: "Doubt is loud. Work is quiet. Choose quiet."),
        Quote(emoji: "🖊️", text: "One line. One idea. One step."),
        Quote(emoji: "♻️", text: "Your effort is never wasted."),
        Quote(emoji: "🪄", text: "You make hard things look possible."),
        Quote(emoji: "📣", text: "Keep going. Someone is rooting for you."),
        Quote(emoji: "🏃", text: "The finish line is built from rounds like this."),
        Quote(emoji: "💚", text: "Be kind to yourself and keep moving."),
        Quote(emoji: "🎁", text: "Focus is a gift you give yourself."),
        Quote(emoji: "🦾", text: "You're stronger than the urge to quit."),
        Quote(emoji: "🏆", text: "Win this round. The rest can wait."),

        Quote(emoji: "🥾", text: "A journey of a thousand miles begins with a single step.", author: "Laozi"), // Tao Te Ching, 64
        Quote(emoji: "🪨", text: "What stands in the way becomes the way.", author: "Marcus Aurelius"), // Meditations, book 5
        Quote(emoji: "🧘", text: "Confine yourself to the present.", author: "Marcus Aurelius"), // Meditations, book 7
        Quote(emoji: "💭", text: "We suffer more often in imagination than in reality.", author: "Seneca"), // Letters, 13
        Quote(emoji: "🌄", text: "Begin at once to live.", author: "Seneca"), // Letters, 101
        Quote(emoji: "🌳", text: "No great thing is created suddenly.", author: "Epictetus"), // Discourses, book 1
        Quote(emoji: "🏅", text: "They can because they think they can.", author: "Virgil"), // Aeneid, book 5
        Quote(emoji: "🦉", text: "Dare to be wise. Begin.", author: "Horace"), // Epistles, book 1
        Quote(emoji: "💧", text: "Dripping water hollows out stone.", author: "Ovid"), // Letters from the Black Sea, book 4
        Quote(emoji: "🏺", text: "Drop by drop is the water pot filled.", author: "The Dhammapada"), // verse 122
        Quote(emoji: "🐢", text: "Slow and steady wins the race.", author: "Aesop"), // The Tortoise and the Hare
        Quote(emoji: "🎭", text: "Things won are done; joy's soul lies in the doing.", author: "William Shakespeare"), // Troilus and Cressida
        Quote(emoji: "🏛️", text: "Great works are performed not by strength, but by perseverance.", author: "Samuel Johnson"), // Rasselas
        Quote(emoji: "👏", text: "Well done is better than well said.", author: "Benjamin Franklin"), // Poor Richard's Almanack
        Quote(emoji: "🪓", text: "Little strokes fell great oaks.", author: "Benjamin Franklin"), // Poor Richard's Almanack
        Quote(emoji: "🎉", text: "Nothing great was ever achieved without enthusiasm.", author: "Ralph Waldo Emerson"), // Circles
        Quote(emoji: "🌾", text: "Learn to labor and to wait.", author: "Henry Wadsworth Longfellow"), // A Psalm of Life
        Quote(emoji: "❤️", text: "Let us, then, be up and doing, with a heart for any fate.", author: "Henry Wadsworth Longfellow"), // A Psalm of Life
        Quote(emoji: "⛵️", text: "To strive, to seek, to find, and not to yield.", author: "Alfred, Lord Tennyson"), // Ulysses
        Quote(emoji: "⚓️", text: "I am the master of my fate, I am the captain of my soul.", author: "W. E. Henley"), // Invictus
        Quote(emoji: "🌌", text: "I am large, I contain multitudes.", author: "Walt Whitman"), // Song of Myself
        Quote(emoji: "✨", text: "I dwell in possibility.", author: "Emily Dickinson"), // I dwell in Possibility
        Quote(emoji: "🌲", text: "The best way out is always through.", author: "Robert Frost"), // A Servant to Servants
        Quote(emoji: "🌻", text: "Great things are done by a series of small things brought together.", author: "Vincent van Gogh"), // letter to Theo, 1882
        Quote(emoji: "🔬", text: "Chance favors only the prepared mind.", author: "Louis Pasteur"), // lecture in Lille, 1854
        Quote(emoji: "🦁", text: "Fortune favors the bold.", author: "Virgil"), // Aeneid, book 10
        Quote(emoji: "🗻", text: "Far better it is to dare mighty things.", author: "Theodore Roosevelt"), // The Strenuous Life
        Quote(emoji: "🕯️", text: "The only thing we have to fear is fear itself.", author: "Franklin D. Roosevelt"), // first inaugural address
        Quote(emoji: "🎎", text: "Fall seven times, stand up eight.", author: "Japanese proverb"),
        Quote(emoji: "🫒", text: "Well begun is half done.", author: "Greek proverb"),
    ]

    static let resting = [
        Quote(emoji: "🎉", text: "Nice work. You earned this."),
        Quote(emoji: "🙆", text: "Stand up, stretch, breathe."),
        Quote(emoji: "🔭", text: "Look at something far away."),
        Quote(emoji: "💧", text: "Get some water. The work can wait."),
        Quote(emoji: "😌", text: "Drop your shoulders. Unclench your jaw."),
        Quote(emoji: "🛋️", text: "Resting is part of the work."),
        Quote(emoji: "🥇", text: "Be proud of that one."),
        Quote(emoji: "🚶", text: "Step away. Good ideas like a walk."),
        Quote(emoji: "🍂", text: "That round is done. Let it go."),
        Quote(emoji: "🤝", text: "You did what you said you'd do."),
        Quote(emoji: "👀", text: "Rest your eyes for a minute."),
        Quote(emoji: "🦒", text: "Roll your neck, slowly."),
        Quote(emoji: "🌬️", text: "Take three slow breaths."),
        Quote(emoji: "🪟", text: "Go find a window."),
        Quote(emoji: "🏝️", text: "Nothing needs you right now."),
        Quote(emoji: "👐", text: "Shake out your hands."),
        Quote(emoji: "👏", text: "Well done. Really."),
        Quote(emoji: "🧠", text: "Your brain is still sorting it out. Let it."),
        Quote(emoji: "🚪", text: "Walk to another room and back."),
        Quote(emoji: "🫖", text: "Put the kettle on."),
        Quote(emoji: "🌟", text: "You're doing better than you think."),
        Quote(emoji: "🎵", text: "Pauses make the music."),
        Quote(emoji: "🦋", text: "Let your mind wander. It knows the way back."),
        Quote(emoji: "🖥️", text: "Leave the screen. It'll be here."),
        Quote(emoji: "🔋", text: "A short rest now saves a long one later."),
        Quote(emoji: "🧘", text: "Stretch your back. It's been holding you up."),
        Quote(emoji: "🍹", text: "Enjoy this. No guilt allowed."),
        Quote(emoji: "✅", text: "One more round behind you."),
        Quote(emoji: "💛", text: "Say something kind to yourself."),
        Quote(emoji: "👣", text: "Feel your feet on the floor."),
        Quote(emoji: "😮‍💨", text: "The hard part is over for now."),
        Quote(emoji: "😉", text: "Blink a few times. Look up."),
        Quote(emoji: "🍃", text: "Breathe out longer than you breathe in."),
        Quote(emoji: "🌊", text: "Even the tide goes out."),
        Quote(emoji: "🤖", text: "You're not a machine. Good."),
        Quote(emoji: "🥛", text: "Refill your glass, then yourself."),
        Quote(emoji: "🧲", text: "Rest is how the effort sticks."),
        Quote(emoji: "🌳", text: "Step outside if you can."),
        Quote(emoji: "🌀", text: "Open a window. Let some air in."),
        Quote(emoji: "💎", text: "You gave it your attention. That's a lot."),
        Quote(emoji: "📦", text: "Let the last problem stay where it is."),
        Quote(emoji: "😊", text: "Smile. You finished something."),
        Quote(emoji: "🦥", text: "Do nothing, on purpose."),
        Quote(emoji: "🍪", text: "Small wins deserve small breaks."),
        Quote(emoji: "🙃", text: "Your shoulders are up again, aren't they?"),
        Quote(emoji: "🍎", text: "Have a snack. You've earned it."),
        Quote(emoji: "🎧", text: "Listen to one song you love."),
        Quote(emoji: "☕️", text: "Five quiet minutes can change an afternoon."),
        Quote(emoji: "🧸", text: "Good effort. Now soften."),
        Quote(emoji: "😴", text: "Close your eyes for a moment."),
        Quote(emoji: "🍵", text: "You can't pour from an empty cup."),
        Quote(emoji: "🚦", text: "Tired is a signal, not a failure."),
        Quote(emoji: "🌱", text: "The next round will be better for this."),
        Quote(emoji: "🌾", text: "Fields need rest between harvests."),
        Quote(emoji: "🙌", text: "Stand tall. Reach for the ceiling."),
        Quote(emoji: "💭", text: "Think of one thing that went well."),
        Quote(emoji: "📍", text: "Be here for a minute, not there."),
        Quote(emoji: "🏅", text: "You kept going. That deserves a pause."),
        Quote(emoji: "💃", text: "Move a little. Your body will thank you."),
        Quote(emoji: "📵", text: "Put the phone down too."),
        Quote(emoji: "🎈", text: "Not every minute has to be useful."),
        Quote(emoji: "🐢", text: "Slow down. You're allowed."),
        Quote(emoji: "🦶", text: "Wiggle your toes. Yes, really."),
        Quote(emoji: "💬", text: "Text someone who makes you laugh."),
        Quote(emoji: "🏔️", text: "Look how far you've come today."),
        Quote(emoji: "☀️", text: "Water, air, light. Pick one."),
        Quote(emoji: "🪴", text: "Let your eyes rest on something green."),
        Quote(emoji: "🍳", text: "Take the long way to the kitchen."),
        Quote(emoji: "🤫", text: "Quiet is good for you."),
        Quote(emoji: "🎁", text: "You don't have to earn rest, but you did."),
        Quote(emoji: "⏰", text: "Come back when it's time, not before."),
        Quote(emoji: "🧶", text: "Unwind. The clock is watching for you."),
        Quote(emoji: "🪁", text: "Loosen your grip on the day."),
        Quote(emoji: "🛑", text: "Your work is better because you stop."),
        Quote(emoji: "🌸", text: "Gentle now. There's more of you to look after."),
        Quote(emoji: "☕️", text: "Warm drink, deep breath, clear head."),
        Quote(emoji: "🪫", text: "Nobody does great work exhausted."),
        Quote(emoji: "🛁", text: "Let that one sink in. Good job."),
        Quote(emoji: "😎", text: "Rest like you mean it."),
        Quote(emoji: "⌨️", text: "Give your wrists a break."),
        Quote(emoji: "🔌", text: "You showed up. Now switch off."),
        Quote(emoji: "🧭", text: "Breathe. You're right where you should be."),
        Quote(emoji: "🌄", text: "The best part of the climb is the view. Look."),
        Quote(emoji: "⏳", text: "Everything can wait a few minutes."),
        Quote(emoji: "🙏", text: "Thank yourself for that round."),

        Quote(emoji: "🌿", text: "Rest is not idleness.", author: "John Lubbock"), // The Use of Life
        Quote(emoji: "🐌", text: "Adopt the pace of nature: her secret is patience.", author: "Ralph Waldo Emerson"), // Education
        Quote(emoji: "🌺", text: "Beauty is its own excuse for being.", author: "Ralph Waldo Emerson"), // The Rhodora
        Quote(emoji: "🧘", text: "The mind must be given relaxation.", author: "Seneca"), // On Tranquility of Mind
        Quote(emoji: "🌅", text: "The sun is new each day.", author: "Heraclitus"), // fragment 6
        Quote(emoji: "🕊️", text: "All shall be well.", author: "Julian of Norwich"), // Revelations of Divine Love
        Quote(emoji: "🌾", text: "I loafe and invite my soul.", author: "Walt Whitman"), // Song of Myself
        Quote(emoji: "🪶", text: "Hope is the thing with feathers.", author: "Emily Dickinson"), // poem of the same name
        Quote(emoji: "🦗", text: "The poetry of earth is never dead.", author: "John Keats"), // On the Grasshopper and Cricket
        Quote(emoji: "🏺", text: "A thing of beauty is a joy for ever.", author: "John Keats"), // Endymion
        Quote(emoji: "🌊", text: "Peace comes dropping slow.", author: "W. B. Yeats"), // The Lake Isle of Innisfree
        Quote(emoji: "🌲", text: "Let Nature be your teacher.", author: "William Wordsworth"), // The Tables Turned
        Quote(emoji: "🥾", text: "In every walk with nature one receives far more than he seeks.", author: "John Muir"), // Steep Trails
        Quote(emoji: "🐑", text: "What is this life if, full of care, we have no time to stand and stare?", author: "W. H. Davies"), // Leisure
        Quote(emoji: "🌈", text: "This too shall pass.", author: "Persian proverb"),
    ]
}
