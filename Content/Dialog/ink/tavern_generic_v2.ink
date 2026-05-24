// ============================================================
// tavern_generic_v2.ink
// Lathmar – The Fallen Depths
// Version 2 – mit RS-System, Greetings, Gambling, Drinks, Quest
// ACTION-Tags werden von TavernDialogController.ProcessInkTags() verarbeitet
// ============================================================

// === NPC-Kontext (von C# vor Start gesetzt) ===
VAR npc_name              = "Stranger"
VAR npc_guild             = "Adventurer"
VAR npc_race              = "Human"
VAR npc_personality       = "Neutral"
VAR npc_rs                = 0
VAR npc_talk_depth        = 2
VAR npc_loves_gambling    = false
VAR npc_can_cheat         = false
VAR npc_can_pickpocket    = false
VAR npc_drink_preference  = "any"
VAR npc_drink_tolerance   = 1
VAR npc_finds_drunk_funny = false
VAR npc_offended_by_drunk = false
VAR has_quest             = false
VAR quest_id              = ""

// === Session State (Runtime) ===
VAR depth_counter              = 0
VAR npc_games_lost             = 0
VAR npc_cheated_this_game      = false
VAR player_caught_gambling     = false
VAR player_caught_pickpocket   = false
VAR player_accused_cheating    = false
VAR npc_won_last_game          = false
VAR player_drinks_this_session = 0
VAR drinks_bought_for_npc      = 0
VAR player_was_kicked_out      = false
VAR quest_offered              = false
VAR quest_accepted             = false
VAR rs_delta                   = 0
VAR _asked_background          = false
VAR _asked_rumor               = false
VAR _pickpocket_triggered      = false

// ============================================================
// ENTRY
// ============================================================

-> start

=== start ===
-> greeting_choice

// ============================================================
// GREETINGS
// ============================================================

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
{ npc_guild == "Paladin" or npc_guild == "Mystic" or npc_guild == "Guardian":
    "{npc_name} straightens slightly and nods. \"Well met. What can I do for you?\""
    ~ rs_delta = 3
- npc_guild == "Barbarian" or npc_personality == "Grumpy":
    "{npc_name} raises an eyebrow. \"Formal. Fine. What do you want.\""
    ~ rs_delta = 1
- else:
    "{npc_name} nods pleasantly. \"Well met.\""
    ~ rs_delta = 1
}
-> [[ACTION:RS_CHANGE]]
-> depth_gate

=== greeting_casual ===
~ depth_counter = depth_counter + 1
{ npc_guild == "Barbarian" or npc_guild == "Bard" or npc_guild == "Adventurer":
    "{npc_name} grins. \"Now there's a tone I can work with. What's on your mind?\""
    ~ rs_delta = 3
- npc_guild == "Paladin" or npc_guild == "Mystic":
    "{npc_name} is politely unmoved. \"Greetings. How can I help?\""
    ~ rs_delta = 0
- else:
    "{npc_name} nods. \"Sit down if you're staying.\""
    ~ rs_delta = 1
}
-> [[ACTION:RS_CHANGE]]
-> depth_gate

=== greeting_boisterous ===
~ depth_counter = depth_counter + 1
{ npc_guild == "Barbarian" or npc_guild == "Thief" or npc_guild == "Swashbuckler":
    "{npc_name}'s face opens up. \"Ha! *matches the toast* Now we're talking.\""
    ~ rs_delta = 5
- npc_guild == "Paladin" or npc_guild == "Monk" or npc_race == "Lignari":
    "{npc_name} watches with calm disapproval. \"I see.\""
    ~ rs_delta = -2
- else:
    "{npc_name} smiles slightly. \"Direct. I appreciate that.\""
    ~ rs_delta = 2
}
-> [[ACTION:RS_CHANGE]]
-> depth_gate

=== greeting_reserved ===
~ depth_counter = depth_counter + 1
{ npc_guild == "Ninja" or npc_guild == "Saboteur" or npc_personality == "Suspicious":
    "A quiet nod back. {npc_name} seems to approve."
    ~ rs_delta = 3
- npc_guild == "Barbarian" or npc_personality == "Talkative":
    "{npc_name} tilts their head. \"You going to say something?\""
    ~ rs_delta = 0
- else:
    "{npc_name} gives you space to settle. \"Take your time.\""
    ~ rs_delta = 1
}
-> [[ACTION:RS_CHANGE]]
-> depth_gate

=== hostile_entry ===
"{npc_name} doesn't welcome you. \"What.\""
+ ["I'll be brief."]    -> shallow_menu
+ [Leave.]              -> leave
-> END

// ============================================================
// DEPTH GATE
// ============================================================

=== depth_gate ===
{ depth_counter >= npc_talk_depth:
    -> full_menu
- else:
    -> shallow_menu
}

=== shallow_menu ===
{ npc_rs < -50: -> hostile_entry }
+ ["Tell me about yourself."]     -> ask_background_shallow
+ ["Heard anything interesting?"] -> ask_rumor_shallow
+ [Leave.]                        -> leave
-> END

=== ask_background_shallow ===
~ depth_counter = depth_counter + 1
~ rs_delta = 1
-> [[ACTION:RS_CHANGE]]
"{npc_name} says a little — enough to show there's more — and then waits."
-> depth_gate

=== ask_rumor_shallow ===
~ depth_counter = depth_counter + 1
~ rs_delta = 1
-> [[ACTION:RS_CHANGE]]
"{npc_name} mentions something in passing. Not the full picture yet."
-> depth_gate

// ============================================================
// FULL MENU
// ============================================================

=== full_menu ===
{ npc_can_pickpocket and not _pickpocket_triggered and depth_counter >= 2:
    ~ _pickpocket_triggered = true
    -> pickpocket_attempt
}
{ has_quest and not quest_offered and depth_counter >= npc_talk_depth + 2:
    -> npc_initiated_quest
}
+ [Ask about work.]                         -> job_intro
+ [Buy a drink.]                            -> drink_choice
+ (npc_loves_gambling)[Play a game.]        -> gambling_offer
+ (not _asked_background)[Ask about {npc_name}.]  -> ask_background
+ (not _asked_rumor)[Ask for rumors.]       -> ask_rumor
+ [Leave.]                                  -> leave
-> END

// ============================================================
// SMALLTALK
// ============================================================

=== ask_background ===
~ _asked_background = true
~ depth_counter = depth_counter + 1
~ rs_delta = 2
-> [[ACTION:RS_CHANGE]]
"{npc_name} gives you the shape of their story — where they came from, what brought them here."
"\"That's the short version. The long one takes more than one conversation.\""
-> full_menu

=== ask_rumor ===
~ _asked_rumor = true
~ depth_counter = depth_counter + 1
~ rs_delta = 1
-> [[ACTION:RS_CHANGE]]
{npc_name} lowers their voice slightly.
"\"Heard something about the lower levels. Strange noises. Not the usual kind.\""
"\"Might be nothing. Might not be.\""
-> full_menu

// ============================================================
// GAMBLING
// ============================================================

=== gambling_offer ===
{ npc_rs < -20:
    "{npc_name} shakes their head. \"I don't play with people I don't trust.\""
    -> full_menu
}
"{npc_name} leans forward. \"A game? Now you're speaking my language.\""
~ rs_delta = 2
-> [[ACTION:RS_CHANGE]]
+ ["Small stakes — just for fun."]   -> gambling_play_low
+ ["Silver on the table."]           -> gambling_play_high
+ ["Maybe later."]                   -> full_menu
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
    -> [[ACTION:RS_CHANGE]]
    ~ npc_games_lost = 0
- else:
    ~ npc_games_lost = npc_games_lost + 1
    { npc_games_lost >= 3:
        -> gambling_npc_frustrated
    - else:
        "{npc_name} looks at the result. \"You play well.\""
        ~ rs_delta = 2
        -> [[ACTION:RS_CHANGE]]
    }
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
    ~ player_caught_gambling = true
    "*You hold the information.*"
    -> post_game
+ ["Call it out."]
    ~ player_accused_cheating = true
    -> gambling_confrontation
-> END

=== gambling_confrontation ===
"\"That was a clean flip, and we both know it.\""
{ npc_personality == "Boastful":
    "{npc_name} laughs. \"Ha. You've got eyes. Fine. Call it even?\""
    ~ rs_delta = -3
    -> [[ACTION:RS_CHANGE]]
- npc_personality == "Grumpy":
    "{npc_name}'s expression closes. \"Prove it.\""
    ~ rs_delta = -8
    -> [[ACTION:RS_CHANGE]]
- else:
    "{npc_name} sits back. \"Fair. We'll call it.\""
    ~ rs_delta = -5
    -> [[ACTION:RS_CHANGE]]
}
-> post_game

=== gambling_npc_frustrated ===
~ npc_games_lost = 0
{ npc_personality == "Boastful":
    "{npc_name} looks at the dice with personal offense. \"This is not representative of my abilities.\""
    ~ rs_delta = -3
    -> [[ACTION:RS_CHANGE]]
- else:
    "{npc_name} shakes their head. \"Not my evening.\""
    ~ rs_delta = -2
    -> [[ACTION:RS_CHANGE]]
}
-> full_menu

=== post_game ===
+ ["Another game?"]     -> gambling_offer
+ ["Good game."]
    ~ rs_delta = 1
    -> [[ACTION:RS_CHANGE]]
    -> full_menu
-> END

// ============================================================
// PICKPOCKET
// ============================================================

=== pickpocket_attempt ===
"*{npc_name}'s eyes flick sideways.* \"Hold on — look at that, at the next table.\""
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
    -> [[ACTION:RS_CHANGE]]
    -> full_menu
+ ["\"I felt that.\""]
    ~ rs_delta = -8
    -> [[ACTION:RS_CHANGE]]
    -> pickpocket_confronted
-> END

=== pickpocket_confronted ===
{ npc_personality == "Boastful":
    "{npc_name} spreads their hands. \"Occupational habit. I'll give it back.\""
    [[ACTION:RETURN_GOLD]]
- else:
    "{npc_name} pauses. \"Technically I was going to give it back.\""
    [[ACTION:RETURN_GOLD]]
}
+ ["We're done here."]   -> leave
+ ["Let it go."]
    ~ rs_delta = 3
    -> [[ACTION:RS_CHANGE]]
    -> full_menu
-> END

// ============================================================
// DRINKS
// ============================================================

=== drink_choice ===
"What are you buying?"
+ ["Beer (2g)"]       -> drink_buy_beer
+ ["Wine (5g)"]       -> drink_buy_wine
+ ["Spirits (10g)"]   -> drink_buy_spirits
+ ["Root Beer (1g)"]  -> drink_buy_rootbeer
+ ["Never mind."]     -> full_menu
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
- drink == npc_drink_preference or npc_drink_preference == "any":
    ~ rs_delta = 5
    -> [[ACTION:RS_CHANGE]]
    { drink == "spirits" and npc_guild == "Barbarian":
        "{npc_name} accepts with genuine approval. \"Now that is the right call.\""
    - drink == "wine" and npc_race == "Elf":
        "{npc_name} examines the cup. \"A passable vintage. Thank you.\""
    - drink == "rootbeer" and npc_guild == "Monk":
        "{npc_name} nods. \"Good choice.\""
    - else:
        "{npc_name} takes the cup. \"Appreciated.\""
    }
    -> drink_tolerance_check
- else:
    ~ rs_delta = -2
    -> [[ACTION:RS_CHANGE]]
    { drink == "rootbeer" and npc_guild == "Barbarian":
        "{npc_name} stares at the cup. \"...This isn't a drink. This is an apology in a cup.\""
    - drink == "beer" and npc_race == "Elf":
        "{npc_name} accepts it without comment and sets it aside."
    - else:
        "{npc_name} accepts it without enthusiasm. \"Right. Thanks.\""
    }
    -> drink_tolerance_check
}

=== drink_refused ===
~ rs_delta = -1
-> [[ACTION:RS_CHANGE]]
{ npc_race == "Lignari":
    "{npc_name} regards the cup. \"I don't absorb alcohol. It would be complicated. I appreciate the intention.\""
- npc_race == "Ithrax":
    "{npc_name} declines with a quiet gesture. \"I do not drink. Biology.\""
- npc_guild == "Monk":
    "{npc_name} waves it aside. \"Not during practice. Thank you.\""
- else:
    "{npc_name} declines. \"Not for me. Thank you.\""
}
-> full_menu

=== drink_tolerance_check ===
{ drinks_bought_for_npc > npc_drink_tolerance:
    -> drink_too_many
- npc_guild == "Barbarian" and drinks_bought_for_npc >= 1:
    -> barbarian_wants_more
- else:
    -> full_menu
}

=== barbarian_wants_more ===
"{npc_name} sets the empty cup down with intent. \"That was a start.\""
+ ["Another round?"]                    -> drink_choice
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
    -> [[ACTION:RS_CHANGE]]
- npc_offended_by_drunk:
    "{npc_name} watches with visible distaste."
    ~ rs_delta = -5
    -> [[ACTION:RS_CHANGE]]
- else:
    "{npc_name} gives you a nod as you go."
    ~ rs_delta = -2
    -> [[ACTION:RS_CHANGE]]
}
[[ACTION:EJECT_PLAYER]]
-> END

// ============================================================
// JOB / QUEST
// ============================================================

=== job_intro ===
{ quest_accepted:
    "{npc_name} looks at you steadily. \"You have the task. Come back when it's done.\""
    -> full_menu
}
{ not has_quest:
    "{npc_name} shakes their head. \"Nothing right now. Come back later.\""
    -> full_menu
}
-> quest_offer_neutral

=== npc_initiated_quest ===
~ quest_offered = true
{ npc_rs >= 20:
    "{npc_name} leans in. \"Actually — I've been meaning to ask. There's something I need done.\""
- npc_rs >= 0:
    "{npc_name} clears their throat. \"I have a task. Pay's fair. Interested?\""
- else:
    "{npc_name} seems to wrestle with something. \"Look. I need someone. You're here.\""
}
+ ["Tell me more."]          -> quest_offer_neutral
+ ["Not interested."]        -> quest_decline_neutral
-> END

=== quest_offer_neutral ===
[[ACTION:QUEST_DETAIL:{quest_id}]]
+ ["I'll take it."]          -> quest_accept
+ ["Not for me, thanks."]    -> quest_decline_friendly
+ ["No."]                    -> quest_decline_neutral
-> END

=== quest_accept ===
~ quest_accepted = true
~ rs_delta = 8
-> [[ACTION:RS_CHANGE]]
[[ACTION:QUEST_ACCEPT:{quest_id}]]
{ npc_personality == "Kind":
    "{npc_name} looks relieved. \"Thank you. I'll be here when you're done.\""
- npc_personality == "Grumpy":
    "\"Good. Don't take too long.\""
- npc_guild == "Barbarian":
    "\"Ha! I knew you had the right look.\""
- else:
    "{npc_name} nods. \"Good. I'll wait.\""
}
-> full_menu

=== quest_decline_friendly ===
~ rs_delta = -2
-> [[ACTION:RS_CHANGE]]
"\"Fair enough. The offer stands.\""
-> full_menu

=== quest_decline_neutral ===
~ rs_delta = -3
-> [[ACTION:RS_CHANGE]]
"{npc_name} accepts this without comment. \"Right.\""
-> full_menu

// ============================================================
// LEAVE
// ============================================================

=== leave ===
{ npc_rs >= 50:
    "\"Come back safe,\"" {npc_name} says. "\"I mean that.\""
- npc_rs < 0:
    "{npc_name} says nothing as you go."
- else:
    "\"Safe travels,\"" {npc_name} says simply.
}
-> END
