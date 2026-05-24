// ============================================================
// tavern_generic.ink
// Lathmar - The Fallen Depths
// Tavern generic v2: Ink owns the conversation flow.
// C# owns persistent side effects through [[ACTION:*]] lines.
// ============================================================

VAR npc_name = "Stranger"
VAR npc_guild = "Adventurer"
VAR npc_race = "Human"
VAR npc_personality = "Neutral"
VAR npc_rs = 0
VAR npc_talk_depth = 2
VAR npc_loves_gambling = false
VAR npc_can_cheat = false
VAR npc_can_pickpocket = false
VAR npc_drink_preference = "any"
VAR npc_drink_tolerance = 1
VAR npc_finds_drunk_funny = false
VAR npc_offended_by_drunk = false
VAR player_name = "Adventurer"
VAR has_quest = false
VAR quest_active = false
VAR quest_id = ""
VAR depth_counter = 0
VAR npc_games_lost = 0
VAR npc_cheated_this_game = false
VAR player_caught_gambling = false
VAR player_caught_pickpocket = false
VAR player_accused_cheating = false
VAR npc_won_last_game = false
VAR player_drinks_this_session = 0
VAR drinks_bought_for_npc = 0
VAR player_was_kicked_out = false
VAR quest_offered = false
VAR quest_accepted = false
VAR rs_delta = 0
VAR _asked_background = false
VAR _asked_rumor = false
VAR _pickpocket_triggered = false

-> start

=== start ===
-> greeting_choice

=== greeting_choice ===
{ npc_rs < -50:
    -> hostile_entry
}
"How do you approach {npc_name}?"
+ ["Good day to you."]
    -> greeting_formal
+ ["Hey there, friend!"]
    -> greeting_casual
+ ["*raises cup* To your health!"]
    -> greeting_boisterous
+ ["*nods quietly and waits*"]
    -> greeting_reserved
-> END

=== greeting_formal ===
~ depth_counter = depth_counter + 1
{ npc_guild == "Paladin":
    "{npc_name} straightens slightly and nods. \"Well met.\""
    ~ rs_delta = 3
- else:
    "{npc_name} nods. \"Well met. What can I do for you?\""
    ~ rs_delta = 1
}
[[ACTION:RS_CHANGE]]
-> depth_gate

=== greeting_casual ===
~ depth_counter = depth_counter + 1
{ npc_guild == "Barbarian":
    "{npc_name} grins. \"Now there's a tone I can work with.\""
    ~ rs_delta = 3
- else:
    "{npc_name} nods. \"Sit down if you're staying.\""
    ~ rs_delta = 1
}
[[ACTION:RS_CHANGE]]
-> depth_gate

=== greeting_boisterous ===
~ depth_counter = depth_counter + 1
{ npc_guild == "Barbarian":
    "{npc_name}'s face opens up. \"Ha! Now we're talking.\""
    ~ rs_delta = 5
- else:
    "{npc_name} watches your toast and gives a thin smile."
    ~ rs_delta = 2
}
[[ACTION:RS_CHANGE]]
-> depth_gate

=== greeting_reserved ===
~ depth_counter = depth_counter + 1
{ npc_personality == "Suspicious":
    "A quiet nod back. {npc_name} seems to appreciate the lack of spectacle."
    ~ rs_delta = 3
- else:
    "{npc_name} gives you space to settle. \"Take your time.\""
    ~ rs_delta = 1
}
[[ACTION:RS_CHANGE]]
-> depth_gate

=== hostile_entry ===
"{npc_name} doesn't welcome you. \"What.\""
+ ["I'll be brief."]
    -> shallow_menu
+ [Leave.]
    -> leave
-> END

=== depth_gate ===
{ depth_counter >= npc_talk_depth:
    -> full_menu
- else:
    -> shallow_menu
}

=== shallow_menu ===
+ ["Tell me about yourself."]
    -> ask_background_shallow
+ ["Heard anything interesting?"]
    -> ask_rumor_shallow
+ [Leave.]
    -> leave
-> END

=== ask_background_shallow ===
~ depth_counter = depth_counter + 1
~ rs_delta = 1
[[ACTION:RS_CHANGE]]
[[ACTION:NPC_BACKSTORY]]
-> depth_gate

=== ask_rumor_shallow ===
~ depth_counter = depth_counter + 1
~ rs_delta = 1
[[ACTION:RS_CHANGE]]
"{npc_name} mentions something in passing. Not the full picture yet."
-> depth_gate

=== full_menu ===
{ npc_can_pickpocket and not _pickpocket_triggered and depth_counter >= 2:
    ~ _pickpocket_triggered = true
    -> pickpocket_attempt
}
{ has_quest and not quest_offered and depth_counter >= npc_talk_depth + 2:
    -> npc_initiated_quest
}
+ [Ask about work.]
    -> job_intro
+ [Buy a drink.]
    -> drink_choice
{ npc_loves_gambling:
    + [Play a game.]
        -> gambling_offer
}
{ not _asked_background:
    + [Ask about {npc_name}.]
        -> ask_background
}
{ not _asked_rumor:
    + [Ask for rumors.]
        -> ask_rumor
}
{ npc_rs >= 20:
    + [Ask {npc_name} to join you.]
        -> hire_offer
}
+ [Leave.]
    -> leave
-> END

=== ask_background ===
~ _asked_background = true
~ depth_counter = depth_counter + 1
~ rs_delta = 2
[[ACTION:RS_CHANGE]]
"{npc_name} gives you the shape of their story - where they came from, what brought them here."
"\"That's the short version. The long one takes more than one conversation.\""
-> full_menu

=== ask_rumor ===
~ _asked_rumor = true
~ depth_counter = depth_counter + 1
~ rs_delta = 1
[[ACTION:RS_CHANGE]]
"{npc_name} lowers their voice slightly."
"\"Heard something about the lower levels. Strange noises. Not the usual kind.\""
-> full_menu

=== gambling_offer ===
{ npc_rs < -20:
    "{npc_name} shakes their head. \"I don't play with people I don't trust.\""
    -> full_menu
}
"{npc_name} leans forward. \"A game? Now you're speaking my language.\""
~ rs_delta = 2
[[ACTION:RS_CHANGE]]
+ ["Small stakes - just for fun."]
    -> gambling_play_low
+ ["Silver on the table."]
    -> gambling_play_high
+ ["Maybe later."]
    -> full_menu
-> END

=== gambling_play_low ===
[[ACTION:DICE_ROLL:1]]
-> gambling_result

=== gambling_play_high ===
[[ACTION:DICE_ROLL:2]]
-> gambling_result

=== gambling_result ===
{ npc_can_cheat and npc_games_lost >= 2:
    ~ npc_cheated_this_game = true
    [[ACTION:PERCEPTION_CHECK:gambling]]
    -> gambling_cheat_outcome
- else:
    -> gambling_fair_outcome
}

=== gambling_fair_outcome ===
{ npc_won_last_game:
    "{npc_name} sweeps the stakes with practiced ease. \"Better luck next time.\""
    ~ rs_delta = 1
    [[ACTION:RS_CHANGE]]
    ~ npc_games_lost = 0
- else:
    ~ npc_games_lost = npc_games_lost + 1
    "{npc_name} looks at the result. \"Mm. You play well.\""
    ~ rs_delta = 2
    [[ACTION:RS_CHANGE]]
}
-> post_game

=== gambling_cheat_outcome ===
{ player_caught_gambling:
    -> gambling_player_notices
- else:
    "{npc_name} collects the stakes with a small smile."
    -> post_game
}

=== gambling_player_notices ===
"Something about that last move doesn't sit right."
+ ["Say nothing. File it away."]
    "*You hold the information.*"
    -> post_game
+ ["Call it out."]
    ~ player_accused_cheating = true
    -> gambling_confrontation
-> END

=== gambling_confrontation ===
"\"That was a clean flip, and we both know it.\""
~ rs_delta = -5
[[ACTION:RS_CHANGE]]
"{npc_name} sits back. \"Fair. We'll call it.\""
-> post_game

=== post_game ===
+ ["Another game?"]
    -> gambling_offer
+ ["Good game."]
    ~ rs_delta = 1
    [[ACTION:RS_CHANGE]]
    -> full_menu
-> END

=== pickpocket_attempt ===
"*{npc_name}'s eyes flick sideways.* \"Hold on - look at that, at the next table.\""
[[ACTION:PERCEPTION_CHECK:pickpocket]]
-> pickpocket_outcome

=== pickpocket_outcome ===
{ player_caught_pickpocket:
    -> pickpocket_noticed
- else:
    "*Nothing much at the next table. {npc_name} turns back, entirely neutral.*"
    -> full_menu
}

=== pickpocket_noticed ===
"Your hand goes to your belt. Something is lighter than it was."
+ ["Say nothing."]
    ~ rs_delta = -2
    [[ACTION:RS_CHANGE]]
    -> full_menu
+ ["I felt that."]
    ~ rs_delta = -8
    [[ACTION:RS_CHANGE]]
    -> pickpocket_confronted
-> END

=== pickpocket_confronted ===
"{npc_name} pauses. \"Technically I was going to give it back.\""
[[ACTION:RETURN_GOLD]]
+ ["We're done here."]
    -> leave
+ ["Let it go."]
    ~ rs_delta = 3
    [[ACTION:RS_CHANGE]]
    -> full_menu
-> END

=== drink_choice ===
"What are you buying?"
+ ["Beer (2g)"]
    -> drink_buy_beer
+ ["Wine (5g)"]
    -> drink_buy_wine
+ ["Spirits (10g)"]
    -> drink_buy_spirits
+ ["Root Beer (1g)"]
    -> drink_buy_rootbeer
+ ["Never mind."]
    -> full_menu
-> END

=== drink_buy_beer ===
[[ACTION:SPEND_GOLD:2]]
~ drinks_bought_for_npc = drinks_bought_for_npc + 1
-> drink_react("beer")

=== drink_buy_wine ===
[[ACTION:SPEND_GOLD:5]]
~ drinks_bought_for_npc = drinks_bought_for_npc + 1
-> drink_react("wine")

=== drink_buy_spirits ===
[[ACTION:SPEND_GOLD:10]]
~ drinks_bought_for_npc = drinks_bought_for_npc + 1
-> drink_react("spirits")

=== drink_buy_rootbeer ===
[[ACTION:SPEND_GOLD:1]]
~ drinks_bought_for_npc = drinks_bought_for_npc + 1
-> drink_react("rootbeer")

=== drink_react(drink) ===
{ npc_drink_preference == "none":
    -> drink_refused
}
{ drink == npc_drink_preference:
    -> drink_preferred
}
{ npc_drink_preference == "any":
    -> drink_preferred
}
-> drink_wrong

=== drink_preferred ===
~ rs_delta = 5
[[ACTION:RS_CHANGE]]
"{npc_name} takes the cup. \"Appreciated.\""
-> drink_tolerance_check

=== drink_wrong ===
~ rs_delta = -2
[[ACTION:RS_CHANGE]]
"{npc_name} accepts it without much enthusiasm. \"Right. Thanks.\""
-> drink_tolerance_check

=== drink_refused ===
~ rs_delta = -1
[[ACTION:RS_CHANGE]]
"{npc_name} declines. \"Not for me. Thank you.\""
-> full_menu

=== drink_tolerance_check ===
{ drinks_bought_for_npc > npc_drink_tolerance:
    -> drink_too_many
}
{ npc_guild == "Barbarian":
    -> barbarian_wants_more
}
-> full_menu

=== barbarian_wants_more ===
"{npc_name} sets the empty cup down with intent. \"That was a start.\""
+ ["Another round?"]
    -> drink_choice
+ ["I think that's enough for now."]
    "{npc_name} shrugs. \"Your call.\""
    -> full_menu
-> END

=== drink_too_many ===
~ player_drinks_this_session = player_drinks_this_session + 1
{ player_drinks_this_session >= 3:
    -> player_ejected
- else:
    "*The room has taken on additional personality.*"
    -> full_menu
}

=== player_ejected ===
~ player_was_kicked_out = true
"The barkeep's hand lands on your shoulder. \"Time to go, friend.\""
{ npc_finds_drunk_funny:
    "{npc_name} watches with visible amusement. \"Come back when you're better at this!\""
    ~ rs_delta = 2
    [[ACTION:RS_CHANGE]]
- else:
    "{npc_name} gives you a nod as you go."
    ~ rs_delta = -2
    [[ACTION:RS_CHANGE]]
}
[[ACTION:EJECT_PLAYER]]
-> END

=== hire_offer ===
{ npc_rs < 20:
    "{npc_name} shakes their head. \"I don't hire out to people I barely know.\""
    -> full_menu
}
"\"You want me along?\" {npc_name} raises an eyebrow."
"\"I'm not cheap. And I have conditions.\""
+ ["Agreed. You're in."]
    -> hire_accept
+ ["I need to think about it."]
    -> full_menu
-> END

=== hire_accept ===
"\"Good.\" {npc_name} stands. \"Lead the way.\""
[[ACTION:HIRE]]
-> END

=== job_intro ===
{ quest_active:
    -> quest_active_check
}
{ not has_quest:
    "{npc_name} shakes their head. \"Nothing right now. Come back later.\""
    -> full_menu
}
-> npc_initiated_quest

=== npc_initiated_quest ===
~ quest_offered = true
"{npc_name} clears their throat. \"I have a task. Pay's fair. Interested?\""
+ ["What kind of task?"]
    -> quest_offer_detail
+ ["Not right now."]
    -> quest_decline_neutral
-> END

=== quest_offer_detail ===
[[ACTION:QUEST_DETAIL:{quest_id}]]
+ ["I'll take it."]
    -> quest_accept
+ ["Not for me, thanks."]
    -> quest_decline_friendly
+ ["No."]
    -> quest_decline_neutral
-> END

=== quest_accept ===
~ quest_accepted = true
~ rs_delta = 8
[[ACTION:RS_CHANGE]]
[[ACTION:QUEST_ACCEPT:{quest_id}]]
"{npc_name} nods. \"Good. I'll wait.\""
-> full_menu

=== quest_decline_friendly ===
~ rs_delta = -2
[[ACTION:RS_CHANGE]]
"\"Fair enough. The offer stands.\""
-> full_menu

=== quest_decline_neutral ===
~ rs_delta = -3
[[ACTION:RS_CHANGE]]
"{npc_name} accepts this without comment. \"Right.\""
-> full_menu

=== quest_active_check ===
"\"Still on that task?\""
+ ["I have what you need."]
    -> quest_return_with_items
+ ["Still working on it."]
    -> full_menu
+ ["I'm dropping the job."]
    -> quest_abandon
-> END

=== quest_return_with_items ===
[[ACTION:QUEST_COMPLETE:{quest_id}]]
~ quest_active = false
"{npc_name} examines what you've brought. \"This is what I needed. You did good.\""
-> full_menu

=== quest_abandon ===
~ quest_active = false
~ rs_delta = -10
[[ACTION:RS_CHANGE]]
[[ACTION:QUEST_ABANDON:{quest_id}]]
"{npc_name}'s expression cools. \"Fine. But don't expect me to ask again soon.\""
-> full_menu

=== leave ===
{ npc_rs >= 50:
    "\"Come back safe,\" {npc_name} says. \"I mean that.\""
- else:
    "\"Safe travels,\" {npc_name} says simply."
}
-> END
