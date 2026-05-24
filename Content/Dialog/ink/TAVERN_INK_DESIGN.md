# Lathmar – Taverne Dialog System
## Ink v2 Design Specification
### RS-System, Greetings, Gambling, Drinks, Quests

---

## 1. Variablen-Übersicht

```ink
// === NPC-Kontext (von C# gesetzt vor Story.Continue()) ===
VAR npc_name          = "Stranger"
VAR npc_guild         = "Adventurer"      // exakter Guild-Name
VAR npc_race          = "Human"
VAR npc_personality   = "Neutral"
VAR npc_rs            = 0                 // -100 bis +100
VAR npc_talk_depth    = 2                 // 1=kurz, 2=mittel, 3=ausführlich

// === Guild-Flags (von C# aus NPC-Definition gesetzt) ===
VAR npc_loves_gambling     = false  // Thief, Bard, Saboteur, Barbarian, Swashbuckler
VAR npc_can_cheat          = false  // Thief, Bard, Saboteur, Swashbuckler (NOT Barbarian)
VAR npc_can_pickpocket     = false  // Thief only
VAR npc_drink_preference   = "any"  // "beer","wine","spirits","rootbeer","none"
VAR npc_drink_tolerance    = 1      // 1=ein Getränk, 2=mehrere, 3=Barbarian (immer mehr)
VAR npc_finds_drunk_funny  = false  // Barbarian, Thief, Bard → true
VAR npc_offended_by_drunk  = false  // Elf, Mystic, Paladin → true

// === Session-State (Runtime) ===
VAR depth_counter          = 0      // zählt Dialog-Runden
VAR npc_games_lost         = 0      // wie oft hat NPC verloren
VAR npc_cheated_this_game  = false
VAR player_caught_cheating = false
VAR player_accused_cheating= false
VAR player_drinks_this_session = 0
VAR player_was_kicked_out  = false
VAR quest_offered          = false
VAR quest_accepted         = false
VAR drinks_bought_for_npc  = 0

// === RS-Delta (wird am Ende jedes Knotens nach C# übertragen) ===
VAR rs_delta = 0
```

---

## 2. RS-Modifier Tabelle (balanciert)

**Designprinzip:** Positive Aktionen sollen in Summe leicht überwiegen. Negative Modifikatoren sind seltener und moderat.

| Aktion | RS-Delta | Bedingung |
|--------|----------|-----------|
| **Begrüßung** | | |
| Begrüßung passend zur Rasse/Gilde | +3 | Guild-Match |
| Begrüßung neutral | +1 | immer |
| Begrüßung unpassend (grob) | -2 | Miss-Match |
| **Trinken** | | |
| Drink kaufen (bevorzugtes Getränk) | +5 | preference match |
| Drink kaufen (neutrales Getränk) | +3 | kein Match, kein Widerspruch |
| Drink kaufen (abgelehntes Getränk) | -2 | preference mismatch |
| Nochmal bestellen (tolerance > 1) | +2 | erste Nachbestellung |
| Nochmal bestellen (tolerance = 1, nach 1) | -3 | NPC wollte nur einen |
| NPC lehnt Drink komplett ab (Lignari etc.) | -1 | npc_drink_preference = "none" |
| **Würfelspiel** | | |
| Spiel anbieten (NPC loves gambling) | +2 | |
| NPC gewinnt | +1 | faire Niederlage |
| Spieler gewinnt | +2 | NPC verliert fair |
| NPC verliert 3x hintereinander | -4 | Frust |
| Betrug entdeckt + freundlich reagiert | +3 | SC merkt, sagt nichts |
| Betrug entdeckt + konfrontiert | -5 | Konfrontation |
| Betrug nicht entdeckt | 0 | |
| **Taschendiebstahl** | | |
| Abgelenkt + nicht gemerkt | 0 | (Gold weg, aber kein RS) |
| Abgelenkt + gemerkt + freundlich | -3 | |
| Abgelenkt + gemerkt + konfrontiert | -8 | |
| **Quests** | | |
| Quest angenommen | +8 | |
| Quest höflich abgelehnt | -2 | |
| Quest grob abgelehnt | -6 | |
| Quest abgebrochen | -10 | |
| Quest abgeschlossen | +15 | |
| **Rauswurf** | | |
| SC wird rausgeworfen (NPC findet es witzig) | +2 | npc_finds_drunk_funny |
| SC wird rausgeworfen (NPC ist pikiert) | -5 | npc_offended_by_drunk |
| SC wird rausgeworfen (neutral) | -2 | default |
| **Sonstiges** | | |
| Gerücht geteilt | +1 | |
| Hintergrund erfragt (erster Mal) | +2 | |
| Mehrfach gleiche Frage | -1 | Wiederholung |

---

## 3. Guild → Behavior-Matrix

```
Guild              loves_gambling  can_cheat  can_pickpocket  drink_pref   tolerance  drunk_funny
─────────────────────────────────────────────────────────────────────────────────────────────────
Thief              true           true       true            any          2          true
Bard               true           true       false           wine/beer    2          true
Saboteur           true           true       false           any          1          false
Barbarian          true           false      false           beer/spirits 3          true
Swashbuckler       true           true       false           wine         2          true
Guardian           false          false      false           beer         1          false
Monk               false          false      false           rootbeer     1          false
Ninja              false          false      false           none         1          false
Ranger             false          false      false           beer         2          false
Paladin            false          false      false           rootbeer     1          false
Gravewalker        false          false      false           spirits      2          false
Wizard             false          false      false           wine         1          false
Mystic             false          false      false           rootbeer     1          false
Beastmaster        false          false      false           any          2          false
Druid              false          false      false           rootbeer     2          false
Alchemist          false          false      false           any          1          false  
Apothecary         false          false      false           any          1          false
Seeker             false          false      false           any          1          false
Elemental Mage     false          false      false           spirits      1          false
Sorcerer           false          false      false           wine         1          false
Adventurer         true           false      false           any          2          true
```

```
Race               drink_pref    tolerance  offended_none  finds_drunk  offended_drunk
──────────────────────────────────────────────────────────────────────────────────────
Human              any           2          false          false        false
Elf                wine          1          false          false        true
Deep-Elf           spirits       2          false          false        false
Kataxi             any           2          false          false        false
Dwarf              beer/spirits  3          false          true         false
Gnome              any           1          false          false        false
Ithrax             none          0          true           false        false
Oromun             any           1          false          false        false
Skarn              beer          2          false          true         false
Lignari            none          0          true           false        true
```

**Regel:** Guild-Wert überschreibt Race-Wert, außer bei `drink_preference = "none"` (Lignari/Ithrax überschreibt alles).

---

## 4. Talk Depth (Gesprächstiefe)

Manche NPCs reden kurz, andere lang. `npc_talk_depth` steuert wie viele Runden nötig sind bevor alle Optionen freigeschaltet werden.

```
Personality    talk_depth
──────────────────────────
Grumpy         1
Stoic          1
Suspicious     1
Pragmatic      1
Wary           2
Fearful        2
Nostalgic      2
Kind           2
Greedy         2
Talkative      3
Curious        3
Boastful       3
Drunk          2 (aber unzuverlässig)
```

```
Guild          talk_depth_modifier
──────────────────────────────────
Barbarian      -1 (min 1)
Ninja          -1 (min 1)
Bard           +1
Gnome          +1
Seeker         +1
```

---

## 5. Ink-Knoten: Greetings

```ink
=== greeting_choice ===
// Spieler wählt Begrüßungsstil
// Vier Optionen die unterschiedliche Züge setzen
"How do you want to approach {npc_name}?"

+ ["Good day to you."]                     → formal
+ ["Hey there, friend!"]                   → casual  
+ ["*raises cup* To your health!"]         → boisterous
+ ["*nods quietly and waits*"]             → reserved
→ END

=== greeting_formal ===
~ depth_counter = depth_counter + 1
{ npc_guild == "Paladin" or npc_guild == "Mystic" or npc_guild == "Guardian":
    "{npc_name} straightens slightly and nods with approval."
    ~ rs_delta = 3
    → [[ACTION:RS_CHANGE]]
    → main_menu
- npc_guild == "Barbarian" or npc_personality == "Grumpy":
    "{npc_name} raises an eyebrow. \"Formal type. Fine. What do you want.\""
    ~ rs_delta = 1
    → [[ACTION:RS_CHANGE]]
    → main_menu
- else:
    "{npc_name} nods pleasantly. \"Well met.\""
    ~ rs_delta = 1
    → [[ACTION:RS_CHANGE]]
    → main_menu
}

=== greeting_casual ===
~ depth_counter = depth_counter + 1
{ npc_guild == "Barbarian" or npc_guild == "Bard" or npc_guild == "Adventurer":
    "{npc_name} grins. \"Now there's a tone I can work with. What's on your mind?\""
    ~ rs_delta = 3
    → [[ACTION:RS_CHANGE]]
    → main_menu
- npc_guild == "Paladin" or npc_guild == "Mystic":
    "{npc_name} is politely unmoved by the informality. \"Greetings. How can I help you?\""
    ~ rs_delta = 0
    → main_menu
- else:
    "{npc_name} nods. \"Hey yourself. Sit down if you're staying.\""
    ~ rs_delta = 1
    → [[ACTION:RS_CHANGE]]
    → main_menu
}

=== greeting_boisterous ===
~ depth_counter = depth_counter + 1
{ npc_guild == "Barbarian" or npc_guild == "Thief" or npc_guild == "Swashbuckler":
    "{npc_name}'s face opens up. \"Ha! *matches the toast* Now we're talking.\""
    ~ rs_delta = 5
    → [[ACTION:RS_CHANGE]]
    → main_menu
- npc_guild == "Paladin" or npc_guild == "Monk" or npc_race == "Lignari":
    "{npc_name} watches you with calm disapproval. \"I see.\""
    ~ rs_delta = -2
    → [[ACTION:RS_CHANGE]]
    → main_menu
- else:
    "{npc_name} smiles slightly. \"Direct. I can appreciate that.\""
    ~ rs_delta = 2
    → [[ACTION:RS_CHANGE]]
    → main_menu
}

=== greeting_reserved ===
~ depth_counter = depth_counter + 1
{ npc_guild == "Ninja" or npc_guild == "Saboteur" or npc_personality == "Suspicious":
    "A quiet nod back. {npc_name} seems to appreciate the lack of announcement."
    ~ rs_delta = 3
    → [[ACTION:RS_CHANGE]]
    → main_menu
- npc_guild == "Barbarian" or npc_personality == "Talkative":
    "{npc_name} tilts their head. \"You going to say something, or just stand there?\""
    ~ rs_delta = 0
    → main_menu
- else:
    "{npc_name} gives you space to settle. \"Take your time.\""
    ~ rs_delta = 1
    → [[ACTION:RS_CHANGE]]
    → main_menu
}
```

---

## 6. Ink-Knoten: Conversation Depth Gate

```ink
=== depth_gate ===
// Prüft ob genug Austausch stattgefunden hat
{ depth_counter >= npc_talk_depth:
    → full_menu
- else:
    → shallow_menu
}

=== shallow_menu ===
// Nur basis-Optionen bis Talk Depth erreicht
+ ["Tell me about yourself."]      → ask_background_shallow
+ ["What can you tell me here?"]   → ask_rumor_shallow
+ [Leave.]                         → leave
→ END

=== ask_background_shallow ===
~ depth_counter = depth_counter + 1
~ rs_delta = 1
→ [[ACTION:RS_CHANGE]]
"{npc_name} gives you a measured look and says a little — not much, but enough to show there's more."
→ depth_gate

=== full_menu ===
// Alle Optionen verfügbar
{ npc_loves_gambling: + ["Want to play a game?"]    → gambling_offer }
{ npc_can_pickpocket: → distraction_setup }  // läuft passiv im Hintergrund
+ ["I'm looking for work."]         → job_intro
+ ["Can I buy you a drink?"]        → drink_choice
+ ["Tell me what you've heard."]    → ask_rumor
{ npc_loves_gambling and npc_rs >= 10: + ["Another game?"] → gambling_offer }
+ ["Ask something personal."]       → ask_background
+ [Leave.]                          → leave
→ END
```

---

## 7. Ink-Knoten: Würfelspiel

```ink
=== gambling_offer ===
{ npc_rs < -20:
    "{npc_name} shakes their head. \"I don't play with people I don't like. Not for fun, anyway.\""
    → full_menu
}
{ npc_loves_gambling:
    "{npc_name} leans forward. \"A game? Now you're speaking my language. What are the stakes?\""
    ~ rs_delta = 2
    → [[ACTION:RS_CHANGE]]
    → gambling_stakes
- else:
    "{npc_name} shrugs. \"Sure. Why not.\""
    → gambling_stakes
}

=== gambling_stakes ===
+ ["Small stakes — just for fun."]     → gambling_play(1)
+ ["Silver on the table."]             → gambling_play(2)
+ ["Forget it."]                       → full_menu
→ END

=== gambling_play(stake_level) ===
// C# führt Würfelwurf durch und setzt Variablen:
// [[ACTION:DICE_ROLL]] → C# schreibt Ergebnis zurück als npc_won_last_game (bool)
[[ACTION:DICE_ROLL:{stake_level}]]
→ gambling_result

=== gambling_result ===
{ npc_can_cheat and npc_games_lost >= 2:
    // NPC versucht zu betrügen
    ~ npc_cheated_this_game = true
    [[ACTION:PERCEPTION_CHECK:gambling]]
    // C# schreibt: player_caught_cheating (bool)
    → gambling_cheat_outcome
- else:
    → gambling_fair_outcome
}

=== gambling_fair_outcome ===
{ npc_won_last_game:
    "{npc_name} sweeps the stakes with practiced ease. \"Better luck next time.\""
    ~ rs_delta = 1
    → [[ACTION:RS_CHANGE]]
    ~ npc_games_lost = 0
    → post_game
- else:
    ~ npc_games_lost = npc_games_lost + 1
    { npc_games_lost >= 3:
        → gambling_npc_frustrated
    - else:
        "{npc_name} looks at the result. \"Mm. You play well.\""
        ~ rs_delta = 2
        → [[ACTION:RS_CHANGE]]
        → post_game
    }
}

=== gambling_cheat_outcome ===
{ player_caught_cheating:
    → gambling_player_notices
- else:
    // NPC gewinnt unbemerkt
    "{npc_name} collects the stakes with a small smile."
    ~ rs_delta = 0
    → post_game
}

=== gambling_player_notices ===
// Spieler merkt es — was tut er?
"Something about that last move doesn't sit right."
+ ["Say nothing. File it away."]
    ~ player_caught_cheating = true
    ~ rs_delta = 0
    "*{npc_name} doesn't know you saw. You hold the information.*"
    → post_game
+ ["Call it out."]
    ~ player_accused_cheating = true
    → gambling_confrontation
→ END

=== gambling_confrontation ===
"\"That was a clean flip, and we both know it,\" you say."
{ npc_personality == "Boastful":
    "{npc_name} laughs — caught, and not particularly ashamed. \"Ha. You've got eyes. Fine. Call it even?\""
    ~ rs_delta = -3
    → [[ACTION:RS_CHANGE]]
- npc_personality == "Grumpy":
    "{npc_name}'s expression closes. \"Prove it.\" The conversation has cooled considerably."
    ~ rs_delta = -8
    → [[ACTION:RS_CHANGE]]
- else:
    "{npc_name} meets your gaze for a moment, then sits back. \"Fair. We'll call it.\""
    ~ rs_delta = -5
    → [[ACTION:RS_CHANGE]]
}
→ post_game

=== gambling_npc_frustrated ===
{ npc_personality == "Grumpy":
    "{npc_name} pushes back from the table. \"Three times. Enough.\""
    ~ rs_delta = -4
    → [[ACTION:RS_CHANGE]]
- npc_personality == "Boastful":
    "{npc_name} looks at the dice with deep personal offense. \"This is not representative of my abilities.\""
    ~ rs_delta = -3
    → [[ACTION:RS_CHANGE]]
- else:
    "{npc_name} shakes their head slowly. \"Not my evening.\""
    ~ rs_delta = -2
    → [[ACTION:RS_CHANGE]]
}
~ npc_games_lost = 0
→ full_menu

=== post_game ===
+ ["Play again?"]     → gambling_offer
+ ["Good game."]
    ~ rs_delta = 1
    → [[ACTION:RS_CHANGE]]
    → full_menu
→ END
```

---

## 8. Ink-Knoten: Taschendiebstahl (Thief only)

```ink
=== distraction_setup ===
// Läuft passiv – Thief NPCs können diesen Trigger einbauen
// Wird von C# ausgelöst wenn npc_can_pickpocket = true und depth_counter >= 1
// Eingebettet in normalen Dialog als zusätzliche NPC-Zeile

=== pickpocket_attempt ===
"*{npc_name}'s eyes flick sideways suddenly.* \"Hold on — look at that, at the next table.\""
[[ACTION:PERCEPTION_CHECK:pickpocket]]
// C# schreibt: player_caught_pickpocket (bool) + gold_stolen (int)
→ pickpocket_outcome

=== pickpocket_outcome ===
{ player_caught_pickpocket:
    → pickpocket_noticed
- else:
    // Gold ist weg, SC merkt nichts
    "*Whatever was at the next table wasn't much. {npc_name} turns back to you, entirely neutral.*"
    → full_menu
}

=== pickpocket_noticed ===
"Your hand goes to your belt. Something is lighter than it was."
+ ["Say nothing. Note it for later."]
    ~ rs_delta = -2
    → [[ACTION:RS_CHANGE]]
    "*You file the information. {npc_name} doesn't know you know.*"
    → full_menu
+ ["\"I felt that.\""]
    ~ rs_delta = -8
    → [[ACTION:RS_CHANGE]]
    → pickpocket_confronted
→ END

=== pickpocket_confronted ===
{ npc_personality == "Boastful":
    "{npc_name} spreads their hands. \"Occupational habit. I'll give it back. Probably.\""
    [[ACTION:RETURN_GOLD]]
- npc_personality == "Grumpy":
    "{npc_name} doesn't deny it. \"You weren't supposed to notice.\""
- else:
    "{npc_name} pauses. Then: \"Technically I was going to give it back.\""
    [[ACTION:RETURN_GOLD]]
}
+ ["Keep the gold. We're done here."]
    → leave
+ ["Let it go this time."]
    ~ rs_delta = 3
    → [[ACTION:RS_CHANGE]]
    "\"Generous of you,\" {npc_name} says, and means it."
    → full_menu
→ END
```

---

## 9. Ink-Knoten: Drink System

```ink
=== drink_choice ===
"\"What's your pleasure?\" the bar staff asks."
+ ["Beer (2g)"]          → buy_drink("beer", 2)
+ ["Wine (5g)"]          → buy_drink("wine", 5)
+ ["Spirits (10g)"]      → buy_drink("spirits", 10)
+ ["Root Beer (1g)"]     → buy_drink("rootbeer", 1)
+ ["Never mind."]        → full_menu
→ END

=== buy_drink(drink_type, cost) ===
[[ACTION:SPEND_GOLD:{cost}]]
~ drinks_bought_for_npc = drinks_bought_for_npc + 1
→ npc_drink_reaction(drink_type)

=== npc_drink_reaction(drink_type) ===
{ npc_drink_preference == "none":
    // Lignari, Ithrax, Ninja etc.
    → drink_refused(drink_type)
- drink_type == npc_drink_preference:
    → drink_preferred(drink_type)
- npc_drink_preference == "any":
    → drink_neutral(drink_type)
- else:
    → drink_wrong(drink_type)
}

=== drink_preferred(drink_type) ===
~ rs_delta = 5
→ [[ACTION:RS_CHANGE]]
{ drink_type == "spirits" and npc_guild == "Barbarian":
    "{npc_name} accepts with genuine approval. \"Now that is the right choice.\""
    → drink_tolerance_check
- drink_type == "wine" and npc_race == "Elf":
    "{npc_name} examines the cup briefly. \"A passable vintage. Thank you.\""
    → drink_tolerance_check
- else:
    "{npc_name} takes the cup. \"You know what to order. Appreciated.\""
    → drink_tolerance_check
}

=== drink_neutral(drink_type) ===
~ rs_delta = 3
→ [[ACTION:RS_CHANGE]]
{ drink_type == "rootbeer":
    "{npc_name} looks at the cup without objection. \"Sensible choice. Thank you.\""
- else:
    "{npc_name} accepts it easily. \"Cheers.\""
}
→ drink_tolerance_check

=== drink_wrong(drink_type) ===
~ rs_delta = -2
→ [[ACTION:RS_CHANGE]]
{ drink_type == "rootbeer" and npc_guild == "Barbarian":
    "{npc_name} stares at the cup. \"...What is this. This isn't a drink. This is an apology in a cup.\""
- drink_type == "beer" and npc_race == "Elf":
    "{npc_name} takes it without comment, but sets it to the side."
- else:
    "{npc_name} accepts it without much enthusiasm. \"Right. Thanks.\""
}
→ drink_tolerance_check

=== drink_refused(drink_type) ===
~ rs_delta = -1
→ [[ACTION:RS_CHANGE]]
{ npc_race == "Lignari":
    "{npc_name} regards the cup with what might be curiosity or concern. \"I don't absorb alcohol. It would be... complicated. I appreciate the intention.\""
- npc_race == "Ithrax":
    "{npc_name} declines with a quiet gesture. \"I do not drink. It is not a preference. It is biology.\""
- npc_guild == "Monk":
    "{npc_name} waves it aside gently. \"I don't drink during practice periods. Thank you.\""
- else:
    "{npc_name} declines. \"Not for me. Thank you.\""
}
→ full_menu

=== drink_tolerance_check ===
{ drinks_bought_for_npc > npc_drink_tolerance:
    → drink_too_many
- npc_guild == "Barbarian" and drinks_bought_for_npc >= 1:
    → barbarian_wants_more
- else:
    → full_menu
}

=== barbarian_wants_more ===
"{npc_name} sets the empty cup down with intent. \"That was a start.\""
+ ["Buy another round."]            → drink_choice
+ ["I think that's enough for now."]
    "{npc_name} shrugs. \"Your call.\""
    → full_menu
→ END

=== drink_too_many ===
// Zu viel getrunken – SC Warnung
~ player_drinks_this_session = player_drinks_this_session + 1
{ player_drinks_this_session >= 3:
    → player_ejected
- else:
    "*The room has started to have some additional personality.*"
    → full_menu
}

=== player_ejected ===
~ player_was_kicked_out = true
"The barkeep's hand descends on your shoulder with the practiced authority of someone who has done this many times."
"\"Time to go, friend.\""

{ npc_finds_drunk_funny:
    "{npc_name} watches you being escorted out with visible amusement. \"Come back when you're better at this!\""
    ~ rs_delta = 2
    → [[ACTION:RS_CHANGE]]
- npc_offended_by_drunk:
    "{npc_name} watches with visible distaste."
    ~ rs_delta = -5
    → [[ACTION:RS_CHANGE]]
- else:
    "{npc_name} gives you a nod as you go. It could mean several things."
    ~ rs_delta = -2
    → [[ACTION:RS_CHANGE]]
}
[[ACTION:EJECT_PLAYER]]
→ END
```

---

## 10. Ink-Knoten: NPC-initiierter Quest-Angebot

```ink
// C# ruft diesen Knoten auf wenn:
// - has_quest = true
// - depth_counter >= npc_talk_depth
// - quest_offered = false
// - eine bestimmte Anzahl Runden vergangen ist (z.B. 3)

=== npc_initiated_quest ===
~ quest_offered = true
{ npc_rs >= 20:
    → quest_offer_friendly
- npc_rs >= 0:
    → quest_offer_neutral
- else:
    → quest_offer_reluctant
}

=== quest_offer_friendly ===
"{npc_name} leans in slightly."
"\"Actually — I've been meaning to ask. There's something I need done, and I think you might be the right person.\""
+ ["Tell me more."]                    → quest_offer_detail
+ ["I'm not really in the market."]   → quest_decline_friendly
→ END

=== quest_offer_neutral ===
"{npc_name} clears their throat."
"\"I have a task I've been holding onto. Not easy work. Pay's fair.\""
"\"Interested?\""
+ ["What kind of task?"]              → quest_offer_detail
+ ["Not right now."]                  → quest_decline_neutral
→ END

=== quest_offer_reluctant ===
"{npc_name} seems to wrestle with something for a moment."
"\"Look. I need someone. You're here. That's the whole of my reasoning right now.\""
+ ["What do you need?"]               → quest_offer_detail
+ ["Find someone else."]              → quest_decline_rude
→ END

=== quest_offer_detail ===
// Leitet weiter zu quest-spezifischem Ink (generiert durch Quest Designer)
[[ACTION:QUEST_DETAIL:{quest_id}]]
→ quest_accept_decline

=== quest_accept_decline ===
+ ["I'll take it."]                   → quest_accepted_node
+ ["Not for me, but thanks."]         → quest_decline_friendly
+ ["No."]                             → quest_decline_neutral
→ END

=== quest_accepted_node ===
~ quest_accepted = true
~ rs_delta = 8
→ [[ACTION:RS_CHANGE]]
[[ACTION:QUEST_ACCEPT:{quest_id}]]
{ npc_personality == "Kind":
    "{npc_name} looks genuinely relieved. \"Thank you. I'll be here when you're done.\""
- npc_personality == "Grumpy":
    "\"Good. Don't take too long.\""
- npc_guild == "Barbarian":
    "\"Ha! I knew you had the right look. Go on then.\""
- else:
    "{npc_name} nods once. \"Good. I'll wait.\""
}
→ full_menu

=== quest_decline_friendly ===
~ rs_delta = -2
→ [[ACTION:RS_CHANGE]]
{ npc_personality == "Kind":
    "\"Of course. Let me know if you change your mind.\""
- else:
    "\"Fair enough. The offer stands.\""
}
→ full_menu

=== quest_decline_neutral ===
~ rs_delta = -3
→ [[ACTION:RS_CHANGE]]
"{npc_name} accepts this with minimal comment. \"Right.\""
→ full_menu

=== quest_decline_rude ===
~ rs_delta = -6
→ [[ACTION:RS_CHANGE]]
{ npc_personality == "Grumpy":
    "\"Fine.\""
- else:
    "{npc_name}'s expression closes slightly. \"Suit yourself.\""
}
→ full_menu
```

---

## 11. C# Integration Notes

### Variablen vor Story.Continue() setzen
```csharp
public void InitializeStory(Story story, TavernNpc npc, NpcMemory memory)
{
    // NPC-Kontext
    story.variablesState["npc_name"]        = npc.Name;
    story.variablesState["npc_guild"]       = npc.Guild;
    story.variablesState["npc_race"]        = npc.Race;
    story.variablesState["npc_personality"] = npc.Personality;
    story.variablesState["npc_rs"]          = (double)memory.RelationshipScore;
    story.variablesState["npc_talk_depth"]  = (double)GetTalkDepth(npc);

    // Guild-Flags
    var flags = GuildBehaviorTable.Get(npc.Guild);
    story.variablesState["npc_loves_gambling"]     = flags.LovesGambling;
    story.variablesState["npc_can_cheat"]          = flags.CanCheat;
    story.variablesState["npc_can_pickpocket"]     = flags.CanPickpocket;
    story.variablesState["npc_drink_preference"]   = flags.DrinkPreference;
    story.variablesState["npc_drink_tolerance"]    = (double)flags.DrinkTolerance;
    story.variablesState["npc_finds_drunk_funny"]  = flags.FindsDrunkFunny;
    story.variablesState["npc_offended_by_drunk"]  = flags.OffendedByDrunk;

    // Race überschreibt Guild bei "none"
    var race = RaceBehaviorTable.Get(npc.Race);
    if (race.DrinkPreference == "none")
        story.variablesState["npc_drink_preference"] = "none";
}
```

### ACTION-Tags parsen
```csharp
// TavernDialogController.ProcessActions()
private void ProcessInkTags(List<string> tags, TavernNpc npc, NpcMemory memory)
{
    foreach (var tag in tags)
    {
        if (tag.StartsWith("ACTION:RS_CHANGE"))
        {
            double delta = (double)_story.variablesState["rs_delta"];
            memory.RelationshipScore = Math.Clamp(
                memory.RelationshipScore + (int)delta, -100, 100);
            _story.variablesState["rs_delta"] = 0.0;
        }
        else if (tag.StartsWith("ACTION:DICE_ROLL:"))
        {
            int stake = int.Parse(tag.Split(':')[2]);
            bool npcWon = DiceGame.Roll(npc, stake);
            _story.variablesState["npc_won_last_game"] = npcWon;
        }
        else if (tag.StartsWith("ACTION:PERCEPTION_CHECK:"))
        {
            string context = tag.Split(':')[2];
            bool caught = PerceptionCheck.Roll(PlayerStats.Wisdom, context);
            _story.variablesState["player_caught_" + context] = caught;
        }
        else if (tag.StartsWith("ACTION:QUEST_ACCEPT:"))
        {
            string questId = tag.Split(':')[2];
            QuestManager.Instance.Activate(questId);
        }
        else if (tag == "ACTION:EJECT_PLAYER")
        {
            TavernService.EjectPlayer();
            _story.variablesState["player_drinks_this_session"] = 0.0;
        }
        else if (tag.StartsWith("ACTION:SPEND_GOLD:"))
        {
            int cost = int.Parse(tag.Split(':')[2]);
            PlayerStats.Gold -= cost;
        }
    }
}
```

### Perception Check (C#)
```csharp
public static class PerceptionCheck
{
    // Schwierigkeit je nach Kontext
    private static readonly Dictionary<string, int> Difficulty = new()
    {
        { "gambling", 14 },    // WIS-Check gegen DC 14
        { "pickpocket", 12 },  // WIS-Check gegen DC 12
    };

    public static bool Roll(int wisdomScore, string context)
    {
        int dc = Difficulty.GetValueOrDefault(context, 13);
        int roll = Random.Shared.Next(1, 21) + WisdomModifier(wisdomScore);
        return roll >= dc;
    }

    private static int WisdomModifier(int wis) => (wis - 10) / 2;
}
```

### NPC-initiierter Quest-Trigger in C#
```csharp
// Im Dialog-Loop nach jeder Runde prüfen:
private void CheckNpcQuestTrigger()
{
    bool questOffered = (bool)_story.variablesState["quest_offered"];
    bool hasQuest     = _npc.QuestPoolIds.Any(QuestManager.IsAvailable);
    double depth      = (double)_story.variablesState["depth_counter"];
    double talkDepth  = (double)_story.variablesState["npc_talk_depth"];

    if (!questOffered && hasQuest && depth >= talkDepth + 2)
    {
        string questId = QuestManager.GetNextAvailable(_npc);
        _story.variablesState["quest_id"] = questId;
        _story.variablesState["has_quest"] = true;
        _story.ChoosePathString("npc_initiated_quest");
    }
}
```

---

## 12. RS-Balance Kontrolle

**Ziel:** Ein vollständiges Tavern-Gespräch mit:
- einer passenden Begrüßung (+3)
- einem passenden Drink (+5)
- einem Würfelspiel (SC verliert fair) (+1)
- Quest angenommen (+8)
- Gerücht erfragt (+1)

**Ergebnis:** +18 RS in einer Session → bewegt NPC von 0 auf 18, von 18 auf 36 → nach ~3 Besuchen im Friendly-Tier.

**Negative Gegenwirkung** bei schlechtem Verhalten:
- Falscher Drink, Quest abgelehnt, rausgeworfen: -12 RS
- Netto over 3 Besuche mit schlechtem Verhalten: -6 bis -10

**Design-Check:** ✅ Positive Pfade überwiegen bei normalem Play. Negative Pfade erfordern aktive schlechte Entscheidungen.

---

*Erstellt für Lathmar – The Fallen Depths*
*Für Claude Code / Codex: Dieses Dokument direkt als Kontext mitgeben.*
