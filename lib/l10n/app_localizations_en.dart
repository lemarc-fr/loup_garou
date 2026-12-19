// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Thiercelieux';

  @override
  String get continueButtonLabel => 'Continue';

  @override
  String get confirmButtonLabel => 'Confirm';

  @override
  String get cancelButtonLabel => 'Cancel';

  @override
  String get goBackToSleepButton => 'Go back to sleep';

  @override
  String get nightFallsAgainButton => 'Night falls again';

  @override
  String get seeGameResultButton => 'See the game result';

  @override
  String get replayVoteButton => 'Replay the vote';

  @override
  String get usePowerButton => 'Use my power';

  @override
  String get doNotUsePowerButton => 'Do not use my power';

  @override
  String get campWolves => 'Werewolf Team';

  @override
  String get campVillagers => 'Villager Team';

  @override
  String get campSolo => 'Alone against all';

  @override
  String get roleLoupGarouName => 'Werewolf';

  @override
  String get roleLoupGarouShortName => 'Werewolf';

  @override
  String get roleLoupGarouPlural => 'Werewolves';

  @override
  String get roleLoupGarouDescription =>
      'Each night, the Werewolves gather to devour a villager. During the day, they blend into the crowd and bluff to avoid being unmasked.';

  @override
  String get roleGrandMechantLoupName => 'Big Bad Wolf';

  @override
  String get roleGrandMechantLoupShortName => 'Big Bad Wolf';

  @override
  String get roleGrandMechantLoupDescription =>
      'He acts with the other Werewolves and, as long as no Werewolf has died, can devour a second victim each night.';

  @override
  String get roleInfectPereDesLoupsName => 'Vile Father of Wolves';

  @override
  String get roleInfectPereDesLoupsShortName => 'Wolf-Father';

  @override
  String get roleInfectPereDesLoupsDescription =>
      'He is a Werewolf. Once per game, he can infect the Werewolves\' victim to turn them into a Werewolf instead of killing them.';

  @override
  String get roleLoupBlancName => 'White Werewolf';

  @override
  String get roleLoupBlancShortName => 'White Wolf';

  @override
  String get roleLoupBlancDescription =>
      'The other Werewolves believe he is one of them, but his goal is to be the last survivor. Every other night, he can secretly eliminate another Werewolf.';

  @override
  String get roleVoyanteName => 'The Seer';

  @override
  String get roleVoyanteShortName => 'Seer';

  @override
  String get roleVoyanteDescription =>
      'Each night, she secretly discovers the true identity of a player of her choice.';

  @override
  String get roleSorciereName => 'The Witch';

  @override
  String get roleSorciereShortName => 'Witch';

  @override
  String get roleSorciereDescription =>
      'She has two single-use potions: a life potion to save the Werewolves\' victim, and a death potion to eliminate a player of her choice.';

  @override
  String get roleChasseurName => 'The Hunter';

  @override
  String get roleChasseurShortName => 'Hunter';

  @override
  String get roleChasseurDescription =>
      'If he dies, by night or by day, he immediately retaliates by shooting another player of his choice.';

  @override
  String get roleCupidonName => 'Cupid';

  @override
  String get roleCupidonShortName => 'Cupid';

  @override
  String get roleCupidonDescription =>
      'On the first night only, he designates two players who fall in love. If one of them dies, the other immediately dies of grief.';

  @override
  String get rolePetiteFilleName => 'The Little Girl';

  @override
  String get rolePetiteFilleShortName => 'Little Girl';

  @override
  String get rolePetiteFilleDescription =>
      'During the Werewolves\' turn, she can open her eyes slightly to spy on them.';

  @override
  String get roleVoleurName => 'The Thief';

  @override
  String get roleVoleurShortName => 'Thief';

  @override
  String get roleVoleurDescription =>
      'On the first night, he looks at the two cards left on the table and may swap his role for one of them.';

  @override
  String get roleSimpleVillageoisName => 'Simple Villager';

  @override
  String get roleSimpleVillageoisShortName => 'Villager';

  @override
  String get roleSimpleVillageoisDescription =>
      'No special power. Their weapons: observation, listening, and the vote when day comes.';

  @override
  String get roleAncienName => 'The Elder';

  @override
  String get roleAncienShortName => 'Elder';

  @override
  String get roleAncienDescription =>
      'Thanks to his wisdom, he survives a first Werewolf attack. If he is killed by the village, the villagers with powers lose their abilities.';

  @override
  String get roleBoucEmissaireName => 'The Scapegoat';

  @override
  String get roleBoucEmissaireShortName => 'Scapegoat';

  @override
  String get roleBoucEmissaireDescription =>
      'If the village vote ends in a tie, he is eliminated instead of the tied players. Before dying, he chooses who may vote the next day.';

  @override
  String get roleIdiotDuVillageName => 'The Village Idiot';

  @override
  String get roleIdiotDuVillageShortName => 'Idiot';

  @override
  String get roleIdiotDuVillageDescription =>
      'If he is condemned by the village vote, he reveals his role and stays alive, but permanently loses his right to vote.';

  @override
  String get roleSalvateurName => 'The Bodyguard';

  @override
  String get roleSalvateurShortName => 'Bodyguard';

  @override
  String get roleSalvateurDescription =>
      'Each night, he protects a player from the Werewolves. He cannot protect the same player two nights in a row.';

  @override
  String get roleEnfantSauvageName => 'The Wild Child';

  @override
  String get roleEnfantSauvageShortName => 'Wild Child';

  @override
  String get roleEnfantSauvageDescription =>
      'At the start of the game, he chooses a role model among the other players. If the role model dies, he becomes a Werewolf.';

  @override
  String get roleJugeBegueName => 'The Stuttering Judge';

  @override
  String get roleJugeBegueShortName => 'Judge';

  @override
  String get roleJugeBegueDescription =>
      'Once per game, he can secretly decide that the village vote will be replayed immediately.';

  @override
  String get roleServanteDevoueeName => 'The Devoted Servant';

  @override
  String get roleServanteDevoueeShortName => 'Servant';

  @override
  String get roleServanteDevoueeDescription =>
      'When a player is eliminated by the vote, she can reveal her role and immediately take their card.';

  @override
  String get roleMontreurDoursName => 'The Bear Tamer';

  @override
  String get roleMontreurDoursShortName => 'Bear Tamer';

  @override
  String get roleMontreurDoursDescription =>
      'Each morning, if a Werewolf is among his living neighbors, the bear growls.';

  @override
  String get roleRenardName => 'The Fox';

  @override
  String get roleRenardShortName => 'Fox';

  @override
  String get roleRenardDescription =>
      'At night, he points at a player: that player and their two living neighbors form a group of three. The narrator tells him whether at least one Werewolf is among them.';

  @override
  String get roleCorbeauName => 'The Raven';

  @override
  String get roleCorbeauShortName => 'Raven';

  @override
  String roleWithFormerRole(String role, String formerRole) {
    return '$role (formerly $formerRole)';
  }

  @override
  String get roleCorbeauDescription =>
      'Each night, he may designate a player who will have two extra votes against them at the next village vote.';

  @override
  String get passDeviceToPlural => 'Pass the phone to the';

  @override
  String get passDeviceToSingular => 'Pass the phone to';

  @override
  String get passDeviceConfirmButton => 'It\'s me, I have the phone';

  @override
  String get homeSubtitle => 'The Werewolves — local party game';

  @override
  String get resumeGameButton => 'Resume game';

  @override
  String get newGameButton => 'New game';

  @override
  String get abandonGameDialogTitle => 'Abandon game?';

  @override
  String get abandonGameDialogMessage =>
      'The current game will be lost and not recorded in statistics.';

  @override
  String get abandonGameConfirmLabel => 'Abandon';

  @override
  String get statsButton => 'Statistics';

  @override
  String get gameSettingsButton => 'Game settings';

  @override
  String get gameRulesButton => 'Game rules';

  @override
  String get gameRulesRolesTitle => 'Roles';

  @override
  String get newGameTitle => 'New game';

  @override
  String get playerCountHowMany => 'How many players?';

  @override
  String get playerCountRangeDescription =>
      'From 5 to 24 players around the table.';

  @override
  String get roleSelectionTitle => 'Role distribution';

  @override
  String get gameSettingsTooltip => 'Game settings';

  @override
  String roleSelectionPlayerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count players',
      one: '1 player',
    );
    return '$_temp0';
  }

  @override
  String get roleSelectionVoleurExtraCards => ' · +2 cards for the Thief';

  @override
  String roleSelectionTooManyRoles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count roles too many',
      one: '1 role too many',
    );
    return '$_temp0';
  }

  @override
  String roleSelectionAutoVillagers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count automatic Simple Villagers',
      one: '1 automatic Simple Villager',
    );
    return '$_temp0';
  }

  @override
  String get playerNamesTitle => 'Players';

  @override
  String get playerNamesInstruction =>
      'Enter each player\'s name in the order they will discover their role.';

  @override
  String playerNamesPlayerLabel(int number) {
    return 'Player $number';
  }

  @override
  String get playerNamesErrorEmpty => 'Each player must have a name.';

  @override
  String get playerNamesErrorDuplicate =>
      'Two players cannot have the same name.';

  @override
  String get dealRolesButton => 'Deal roles';

  @override
  String get roleRevealSubtitle =>
      'Your role will be displayed. Make sure no one else is looking at the screen.';

  @override
  String roleRevealPlayerProgress(int current, int total) {
    return 'Player $current / $total';
  }

  @override
  String get roleRevealTapToDiscover => 'Tap to discover your role';

  @override
  String get roleRevealRevealButton => 'Reveal my role';

  @override
  String get roleRevealHideButton => 'I\'ve seen it, hide my role';

  @override
  String get boucEmissaireTitle => 'The Scapegoat';

  @override
  String get chasseurTitle => 'The Hunter';

  @override
  String get chasseurInstruction =>
      'You have been eliminated. Choose immediately a player to take down with you.';

  @override
  String get corbeauSubtitle => 'Choose your victim';

  @override
  String get corbeauTitle => 'The Raven';

  @override
  String get corbeauInstruction =>
      'Designate a player who will receive two votes against them in the village vote, or pass tonight.';

  @override
  String get cupidonSubtitle => 'It is Cupid\'s turn. Wake up.';

  @override
  String get cupidonTitle => 'Cupid';

  @override
  String cupidonInstruction(int count, int max) {
    return 'Designate the two Lovers ($count/$max). You can choose yourself.';
  }

  @override
  String get cupidonConfirmButton => 'Confirm Lovers';

  @override
  String get loversRevealTitle => 'Night message';

  @override
  String get loversRevealPassSubtitle =>
      'A secret message may be waiting for you. Make sure nobody else is looking at the screen.';

  @override
  String get loversRevealLoverHeadline => 'Cupid\'s arrow has struck you!';

  @override
  String get loversRevealNothingHeadline => 'No message for you';

  @override
  String get loversRevealNothingBody =>
      'Nothing happened to you. Keep a straight face!';

  @override
  String get loversRevealDoneButton => 'Got it, back to sleep';

  @override
  String loverBondMessage(String name) {
    return 'You and $name are the Lovers.';
  }

  @override
  String get loverBondRule =>
      'If one of you dies, the other immediately dies of grief. Keep your secret!';

  @override
  String get roleSelectionRandomLovers => 'Add two randomly drawn Lovers';

  @override
  String get roleSelectionRandomLoversHint =>
      'They will find out when discovering their role.';

  @override
  String get settingRandomLoversInsteadOfCupidonLabel =>
      'Random Lovers (no Cupid)';

  @override
  String get settingRandomLoversInsteadOfCupidonDescription =>
      'If enabled, Cupid is no longer offered: a checkbox in the role distribution adds two randomly drawn Lovers, who find out when discovering their role. If disabled, Cupid designates the Lovers on the first night, then the phone goes round every player to tell them secretly.';

  @override
  String get enfantSauvageTitle => 'The Wild Child';

  @override
  String get enfantSauvageInstruction =>
      'Choose your role model. If they die, you will immediately join the Werewolves.';

  @override
  String get enfantSauvagePassTo => 'the Wild Child';

  @override
  String get enfantSauvageCheckSubtitle =>
      'It is the Wild Child\'s turn. Wake up.';

  @override
  String get enfantSauvageModelAliveInstruction =>
      'Your role model is still alive: you remain a simple villager without any special power.';

  @override
  String get enfantSauvageRevealOverline => 'Village announcement';

  @override
  String get enfantSauvageRevealTitle => 'The Wild Child has joined the pack';

  @override
  String get enfantSauvageRevealBody =>
      'Their role model has just died. Now a Werewolf, the Wild Child will wake up with the other wolves from the next night on. Their identity remains secret.';

  @override
  String get enfantSauvageMutationTitle => 'Transformation';

  @override
  String get enfantSauvageMutationInstruction =>
      'Their role model has died: the Wild Child now joins the pack.';

  @override
  String get grandMechantLoupSubtitle =>
      'Wake up alone, the other Werewolves may go back to sleep.';

  @override
  String get grandMechantLoupTitle => 'The Big Bad Wolf';

  @override
  String grandMechantLoupInstructionWithVictim(String name) {
    return 'The Werewolves have already chosen $name. As long as no Werewolf has died, you may choose a second victim.';
  }

  @override
  String get grandMechantLoupInstructionNoVictim =>
      'As long as no Werewolf has died, you may choose a second victim tonight.';

  @override
  String get skipPowerThisNightButton => 'Do not use my power tonight';

  @override
  String get idiotDuVillageRevealTitle => 'The Village Idiot';

  @override
  String idiotDuVillageRevealInstruction(String name) {
    return 'The village voted against $name, but they reveal their role and survive.';
  }

  @override
  String idiotDuVillageVoteLossMessage(String name) {
    return '$name permanently loses the right to vote.';
  }

  @override
  String get infectPereDesLoupsSubtitle => 'It is your turn. Wake up alone.';

  @override
  String get infectPereDesLoupsTitle => 'Vile Father of Wolves';

  @override
  String infectPereDesLoupsInstructionWithVictim(String name) {
    return 'The Werewolves chose $name. Do you want to infect them instead of letting them die?';
  }

  @override
  String get infectPereDesLoupsInstructionNoVictim =>
      'The Werewolves did not choose anyone tonight.';

  @override
  String get infectPereDesLoupsInfectButton => 'Infect';

  @override
  String get infectPereDesLoupsDoNotInfectButton => 'Do not infect';

  @override
  String get jugeBegueSubtitle =>
      'It is the Stuttering Judge\'s turn. Nobody else must know who they are.';

  @override
  String get jugeBegueTitle => 'The Stuttering Judge';

  @override
  String get jugeBegueInstruction =>
      'Once per game, you can secretly decide that the village vote will be replayed immediately.';

  @override
  String get jugeBegueQuestion => 'Do you want to use this power now?';

  @override
  String get loupBlancSubtitle => 'Choose your victim';

  @override
  String get loupBlancTitle => 'The White Werewolf';

  @override
  String get loupBlancInstruction =>
      'Choose another Werewolf to eliminate secretly, or pass tonight.';

  @override
  String get loupsSubtitle => 'Wake up and silently agree on your victim.';

  @override
  String get loupsTitle => 'The Werewolves';

  @override
  String get loupsInstruction =>
      'Agree in silence, then designate your victim.';

  @override
  String get petiteFilleSubtitle => 'It is the Little Girl\'s turn. Wake up.';

  @override
  String get petiteFilleTitle => 'The Little Girl';

  @override
  String get petiteFilleInstruction =>
      'You can try to spy on the Werewolves. Stay discreet...';

  @override
  String get petiteFilleWarning =>
      'Warning: if the Werewolves catch you, you will take the place of their victim.';

  @override
  String get petiteFilleSpyButton => 'Peek and spy';

  @override
  String get petiteFilleSleepButton => 'Stay peacefully asleep';

  @override
  String get renardSubtitle => 'It is the Fox\'s turn. Wake up.';

  @override
  String get renardTitle => 'The Fox';

  @override
  String renardInstruction(int count, int max) {
    return 'Choose three neighboring players ($count/$max).';
  }

  @override
  String get renardInstructionCenter =>
      'Pick a player: they and their two living neighbors will be sniffed.';

  @override
  String get renardResultWolfFound =>
      'There is at least one werewolf among these three players! You keep your power and can use it again tomorrow night.';

  @override
  String get renardResultNoWolf =>
      'No werewolf among these three players: they are all innocent! But you permanently lose your power.';

  @override
  String get renardResultTrioLabel =>
      'The chosen player and their two neighbors:';

  @override
  String get salvateurSubtitle => 'Wake up and designate the one you protect.';

  @override
  String get salvateurTitle => 'The Bodyguard';

  @override
  String get salvateurInstruction =>
      'Choose the player protected from attacks tonight (not the same as last night).';

  @override
  String get servanteDevoueeSubtitle =>
      'It is the Devoted Servant\'s turn. Wake up.';

  @override
  String get servanteDevoueeTitle => 'The Devoted Servant';

  @override
  String servanteDevoueeInstruction(String name) {
    return '$name has just been eliminated. Do you want to take their role?';
  }

  @override
  String get servanteDevoueeTakeRoleButton => 'Yes, take this role';

  @override
  String get servanteDevoueeKeepRoleButton => 'No, remain Devoted Servant';

  @override
  String get sorciereSubtitle => 'It is the Witch\'s turn. Wake up.';

  @override
  String get sorciereTitle => 'The Witch';

  @override
  String sorciereInstructionWithVictim(String name) {
    return 'Tonight, the Werewolves chose $name.';
  }

  @override
  String get sorciereInstructionNoVictim =>
      'Tonight, the Werewolves did not choose anyone.';

  @override
  String sorciereUseLifePotion(String name) {
    return 'Use life potion to save $name';
  }

  @override
  String get sorciereLifePotionAlreadyUsed => 'Life potion already used.';

  @override
  String get sorciereSelfSaveBlocked =>
      'You are the designated victim, but you cannot save yourself.';

  @override
  String get sorciereNoVictimToSave => 'No victim to save tonight.';

  @override
  String get sorciereUseDeathPotion => 'Use death potion';

  @override
  String get sorciereChooseDeathPotionTarget =>
      'Choose the victim of the potion:';

  @override
  String get sorciereDeathPotionAlreadyUsed => 'Death potion already used.';

  @override
  String get confirmAndGoBackToSleepButton => 'Confirm and go back to sleep';

  @override
  String get voleurSubtitle => 'It is the Thief\'s turn. Wake up.';

  @override
  String get voleurTitle => 'The Thief';

  @override
  String get voleurInstruction =>
      'Look at the two remaining cards and choose whether to swap your role.';

  @override
  String get voleurBothWolvesWarning =>
      'Both cards are Werewolves: you must take one!';

  @override
  String get voleurExchangeRoleButton => 'Exchange my role for this one';

  @override
  String get voleurKeepCurrentRoleButton => 'Keep my current role';

  @override
  String get voyanteSubtitle => 'It is the Seer\'s turn. Wake up.';

  @override
  String get voyanteTitle => 'The Seer';

  @override
  String voyanteObservedTargetInstruction(String name) {
    return 'You observed $name. Their role is revealed.';
  }

  @override
  String get voyanteDoneButton => 'I have seen, continue';

  @override
  String get voyanteChooseTargetInstruction =>
      'Choose a player to discover their role.';

  @override
  String dayRevealDayRises(int day) {
    return 'Day $day rises';
  }

  @override
  String get dayRevealNoDeaths => 'Miracle! Nobody died tonight.';

  @override
  String get dayRevealMultipleDeaths => 'The village mourns its dead...';

  @override
  String get dayRevealSingleDeath => 'The village mourns its dead...';

  @override
  String get montreurDoursGrowlsText =>
      'The Bear Tamer\'s bear growls: a Werewolf is hiding among its neighbors.';

  @override
  String get montreurDoursCalmText =>
      'The Bear Tamer\'s bear remains calm tonight.';

  @override
  String get villageWakesUpButton => 'The village wakes up';

  @override
  String get deathCauseDevoreParLesLoups => 'devoured by Werewolves';

  @override
  String get deathCausePotionDeMort => 'poisoned by the Witch';

  @override
  String get deathCauseChagrinDAmourCupidon => 'died of a broken heart';

  @override
  String get deathCauseVengeanceDuChasseur => 'shot by the Hunter';

  @override
  String get deathCauseVote => 'hanged by the village';

  @override
  String get deathCauseTueParLoupBlanc => 'killed by the White Werewolf';

  @override
  String get debateTitle => 'Debate';

  @override
  String get debateVillageDebates => 'The village debates';

  @override
  String get debateInstruction =>
      'The survivors discuss to unmask Werewolves. Werewolves must bluff to pass as villagers.';

  @override
  String get endGameTitle => 'Game Over';

  @override
  String get endGameWinnerVillage => 'The Village wins!';

  @override
  String get endGameWinnerWolves => 'The Werewolves win!';

  @override
  String get endGameWinnerLovers => 'The Lovers win!';

  @override
  String get endGameWinnerSolo => 'Solo victory!';

  @override
  String get endGameWinnerNobody => 'Nobody survived: no winner';

  @override
  String get endGameViewStatsButton => 'View statistics';

  @override
  String get endGameReturnHomeButton => 'Return to home';

  @override
  String get mayorElectionExplainText => 'You are going to elect the Mayor';

  @override
  String get mayorElectionTitle => 'Mayor election';

  @override
  String get mayorElectionInstruction =>
      'Each player designates the future village mayor.';

  @override
  String get mayorRevealTitle => 'The village has chosen its mayor';

  @override
  String get mayorRevealSubtitle =>
      'Their vote will count twice in village votes.';

  @override
  String get mayorRevealContinueButton => 'Continue to the debate';

  @override
  String get mayorSuccessionTitle => 'Mayor succession';

  @override
  String get mayorSuccessionInstruction =>
      'The mayor has died. Before drawing their last breath, they designate their successor.';

  @override
  String get nightIntroFirstNight => 'Night falls on Thiercelieux';

  @override
  String nightIntroOtherNights(int night) {
    return 'Night $night falls again';
  }

  @override
  String get nightIntroSleepInstruction =>
      'The whole village closes their eyes and goes to sleep.\nPlace the phone in the center of the table.';

  @override
  String get nightIntroEveryoneAsleepButton => 'Everyone is asleep';

  @override
  String get nightGoBackToSleepTitle => 'You may go back to sleep';

  @override
  String get nightGoBackToSleepInstruction =>
      'Close your eyes. The village continues to sleep...';

  @override
  String get voteSecretSubtitle => 'Secret vote: other players must not look.';

  @override
  String get voteRunoffTieNotice =>
      'Tie in previous round — revoting among tied candidates.';

  @override
  String get powerLossPrivatePassSubtitle =>
      'Private information will be shown. Make sure no one else looks at the screen.';

  @override
  String get powerLossTitle => 'Wisdom fades';

  @override
  String powerLossPlayerCount(int current, int total) {
    return 'Player $current / $total';
  }

  @override
  String get powerLossAncienHangedHeadline =>
      'The village mistakenly hanged the Elder.';

  @override
  String get powerLossReallyLostNotice =>
      'Deprived of their wisdom, you lose your gift:';

  @override
  String get powerLossNowSimpleVillageois => 'You are now a Simple Villager.';

  @override
  String get powerLossFakeGiftNotice =>
      'The Elder\'s wisdom grants you a gift:';

  @override
  String get powerLossFakeGiftName => 'Gift of Deep Sleep';

  @override
  String get powerLossFakeGiftUseless =>
      '...completely useless. Nothing changes for you.';

  @override
  String get powerLossKeepSecretWarning =>
      'Keep it to yourself: nobody else at the table should know what was shown on this screen.';

  @override
  String get powerLossUnderstoodButton => 'Understood, hide';

  @override
  String get powerLossPublicExplanation =>
      'Deprived of their wisdom, some villagers felt their gift fade... but only they know who.';

  @override
  String get villageVoteTitle => 'Village vote';

  @override
  String get villageVoteInstruction =>
      'Each player designates the suspect to eliminate.';

  @override
  String get voteResultTitle => 'Vote result';

  @override
  String get voteResultNoDeaths => 'The village did not eliminate anyone.';

  @override
  String get voteResultVillageHasVoted => 'The village has voted...';

  @override
  String get gameSettingsTitle => 'Game settings';

  @override
  String get settingsAppSectionTitle => 'Application';

  @override
  String get settingsGameRulesSectionTitle => 'Game rules';

  @override
  String get settingsLanguageLabel => 'Language';

  @override
  String get settingsLanguageDescription => 'Language used throughout the app.';

  @override
  String get settingsLanguageSystem => 'System';

  @override
  String get settingsSoundNarrationLabel => 'Narrator voice';

  @override
  String get settingsSoundNarrationDescription =>
      'At night, a voice announces which role wakes up or goes back to sleep, so nobody needs to read the screen.';

  @override
  String get settingsSoundMusicLabel => 'Ambient music';

  @override
  String get settingsSoundMusicDescription =>
      'Soft music loops during the night and covers the sounds of whoever is playing.';

  @override
  String get settingAllowWerewolfToKillThemselvesLabel =>
      'Werewolves can devour each other';

  @override
  String get settingAllowWerewolfToKillThemselvesDescription =>
      'If enabled, a Werewolf can be chosen as the victim by their teammates during the Werewolves\' turn.';

  @override
  String get settingAllowHunterToShootAfterWitchDeathCauseLabel =>
      'The Hunter can shoot if killed by the Witch';

  @override
  String get settingAllowHunterToShootAfterWitchDeathCauseDescription =>
      'If enabled, the Hunter can still use his shot after being poisoned by the Witch.';

  @override
  String get settingAllowWitchToPlayIfWerewolfDeathCauseLabel =>
      'The Witch plays even if targeted by the Werewolves';

  @override
  String get settingAllowWitchToPlayIfWerewolfDeathCauseDescription =>
      'If enabled, the Witch is still woken up for her turn even when she is the Werewolves\' victim that night. If disabled, she does not play and dies directly, without using her potions.';

  @override
  String get settingAllowWitchToSaveHerselfLabel =>
      'The Witch can save herself';

  @override
  String get settingAllowWitchToSaveHerselfDescription =>
      'If enabled, the Witch can use her life potion on herself when she is the Werewolves\' victim.';

  @override
  String get settingEnfantSauvagePublicRevealLabel =>
      'Wild Child\'s transformation announced to everyone';

  @override
  String get settingEnfantSauvagePublicRevealDescription =>
      'If enabled, the Wild Child\'s transformation is revealed publicly as soon as their role model dies (no night screen). If disabled, nothing is announced: the Wild Child is told secretly at the start of the next night.';

  @override
  String get settingHunterCanOverturnFinishedGameLabel =>
      'The Hunter can overturn a won game';

  @override
  String get settingHunterCanOverturnFinishedGameDescription =>
      'If enabled, the Hunter shoots before the game is decided: when his death seems to hand victory to a side, his bullet can still change the outcome. If disabled, the game ends at once, without his shot.';

  @override
  String get settingVoleurPlaysNewRoleFirstNightLabel =>
      'The Thief plays his new role on the first night';

  @override
  String get settingVoleurPlaysNewRoleFirstNightDescription =>
      'If enabled, the role taken from the table (Seer, Werewolf, Cupid...) is called on the first night. If disabled, it only plays from the next night on: a first-night role (Cupid, Wild Child) will then never act.';

  @override
  String get settingInfectCanInfectProtectedVictimLabel =>
      'The Infect Father can infect a protected victim';

  @override
  String get settingInfectCanInfectProtectedVictimDescription =>
      'If enabled, the Infect Father of Wolves infects the wolves\' victim even when the Savior protects them. If disabled, the protection also prevents the infection, and the Infect Father keeps his power for another night.';

  @override
  String get settingInfectedKeepsPowerLabel =>
      'The infected player keeps their power';

  @override
  String get settingInfectedKeepsPowerDescription =>
      'If enabled, the player infected by the Infect Father joins the pack while keeping their role and power (an infected Seer still probes, for the wolves). If disabled, they become a plain Werewolf.';

  @override
  String get settingMayorBreaksTiesLabel => 'Tied vote: the mayor decides';

  @override
  String get settingMayorBreaksTiesDescription =>
      'If enabled, when the village vote ends in a tie, the mayor chooses who is eliminated among the tied players. With no living mayor (or if disabled), the next option applies. A living Scapegoat comes first: he is the one eliminated.';

  @override
  String get settingTieMeansNoEliminationLabel =>
      'Tied vote: nobody is eliminated';

  @override
  String get settingTieMeansNoEliminationDescription =>
      'If enabled, a tie the mayor does not settle eliminates nobody that day. If disabled, the village votes again between the tied players.';

  @override
  String get settingIdiotDiesOnSecondVoteLabel =>
      'The Village Idiot is spared only once';

  @override
  String get settingIdiotDiesOnSecondVoteDescription =>
      'If enabled, an already unmasked Idiot dies if the vote designates him again. If disabled, he survives every vote.';

  @override
  String get settingLoupBlancMustBeLastSurvivorLabel =>
      'The White Werewolf blocks the wolves\' victory';

  @override
  String get settingLoupBlancMustBeLastSurvivorDescription =>
      'If enabled, while the White Werewolf lives the wolves cannot win: the game goes on until he is alone or dead. If disabled, the wolves win as soon as they outnumber the others, and the White Werewolf loses with the village.';

  @override
  String get settingAncienPowerLossByAnyVillagerLabel =>
      'The Elder killed by a villager costs the village its powers';

  @override
  String get settingAncienPowerLossByAnyVillagerDescription =>
      'If enabled, the villagers lose their powers if the Elder is hanged, poisoned by the Witch or shot by the Hunter. If disabled, only if he is hanged by the vote.';

  @override
  String get infectedRevealTitle => 'Infection';

  @override
  String get infectedRevealInstruction =>
      'The Werewolves have infected you: you are now part of the pack. You wake up with them from tonight on.';

  @override
  String infectedRevealKeepsPower(String role) {
    return 'You keep your power as $role.';
  }

  @override
  String roleInfected(String role) {
    return '$role, infected';
  }

  @override
  String get loupsNoPossibleVictimButton => 'No possible victim tonight';

  @override
  String get boucEmissaireVotersInstruction =>
      'Before dying, choose who may vote tomorrow: tap players to remove or add them.';

  @override
  String boucEmissaireConfirmVoters(int count) {
    return 'Confirm ($count voter(s) tomorrow)';
  }

  @override
  String voteRestrictedByBouc(String names) {
    return 'The Scapegoat only allowed these players to vote today: $names.';
  }

  @override
  String get voteTieRuleBouc =>
      'In case of a tie, the Scapegoat is eliminated.';

  @override
  String get voteTieRuleMayor =>
      'In case of a tie, the mayor chooses who is eliminated among the tied players.';

  @override
  String get voteTieRuleNobody => 'In case of a tie, nobody is eliminated.';

  @override
  String get voteTieRuleRunoff =>
      'In case of a tie, vote again between the tied players.';

  @override
  String get voteTieButton => 'Tie';

  @override
  String get voteTieMayorTitle => 'Tie!';

  @override
  String voteTieMayorInstruction(String mayor) {
    return '$mayor, as mayor, chooses who is eliminated among the tied players.';
  }

  @override
  String get voteResultTieBouc =>
      'Tie: the Scapegoat is eliminated instead of the tied players.';

  @override
  String get voteResultTieMayor => 'Tie: the mayor decided.';

  @override
  String get voteResultTieNobody => 'Tie: nobody is eliminated.';

  @override
  String get statsTitle => 'Statistics';

  @override
  String get statsResetTooltip => 'Reset statistics';

  @override
  String get statsResetDialogTitle => 'Reset statistics?';

  @override
  String get statsResetDialogMessage =>
      'All game history will be permanently deleted.';

  @override
  String get statsResetConfirmLabel => 'Reset';

  @override
  String get statsEmptyMessage =>
      'No games recorded yet.\nPlay a full game to see your statistics here.';

  @override
  String statsCardSummary(int gamesPlayed, int winRate) {
    String _temp0 = intl.Intl.pluralLogic(
      gamesPlayed,
      locale: localeName,
      other: '$gamesPlayed games',
      one: '1 game',
    );
    return '$_temp0 · $winRate% win rate';
  }

  @override
  String statsFavoriteSuffix(String roleName) {
    return ' · $roleName favorite';
  }

  @override
  String statsWinsAbbr(int wins) {
    return '$wins W';
  }

  @override
  String statsLossesAbbr(int losses) {
    return '$losses L';
  }

  @override
  String get gameProgressSheetTitle => 'Game summary';

  @override
  String gameProgressNightCounter(int number) {
    return 'Night $number';
  }

  @override
  String gameProgressDayCounter(int number) {
    return 'Day $number';
  }

  @override
  String get gameProgressStarting => 'The game begins...';

  @override
  String get gameProgressInProgress => 'In progress';

  @override
  String get gameProgressInProgressDots => 'In progress...';

  @override
  String gameProgressNightTitle(int number) {
    return 'Night $number';
  }

  @override
  String gameProgressDayTitle(int number) {
    return 'Day $number';
  }

  @override
  String get phaseNightVoleur => 'The Thief';

  @override
  String get phaseNightCupidon => 'Cupid';

  @override
  String get phaseNightLoversReveal => 'Lovers reveal';

  @override
  String get phaseNightEnfantSauvage => 'The Wild Child — role model choice';

  @override
  String get phaseNightSalvateur => 'The Bodyguard';

  @override
  String get phaseNightVoyante => 'The Seer';

  @override
  String get phaseNightLoups => 'The Werewolves';

  @override
  String get phaseNightPetiteFille => 'The Little Girl';

  @override
  String get phaseNightLoupBlanc => 'The White Werewolf';

  @override
  String get phaseNightGrandMechantLoup => 'The Big Bad Wolf';

  @override
  String get phaseNightEnfantSauvageCheck => 'The Wild Child';

  @override
  String get phaseNightInfectPereDesLoups => 'Vile Father of Wolves';

  @override
  String get phaseNightRenard => 'The Fox';

  @override
  String get phaseNightCorbeau => 'The Raven';

  @override
  String get phaseNightSorciere => 'The Witch';

  @override
  String get phaseChasseurRevange => 'Hunter\'s Revenge';

  @override
  String get phaseSuccessionMaire => 'Mayor Succession';

  @override
  String get phaseEnfantsauvageReveal => 'Wild Child Transformation';

  @override
  String get phaseDayReveal => 'Village Waking';

  @override
  String get phaseMayorElectionExplain => 'Mayor Election';

  @override
  String get phaseMayorElection => 'Vote for Mayor';

  @override
  String get phaseMayorReveal => 'Election Result';

  @override
  String get phaseDebate => 'Debate';

  @override
  String get phaseJugeBegueDecision => 'The Stuttering Judge';

  @override
  String get phaseVillageVote => 'Village Vote';

  @override
  String get phaseVoteResult => 'Vote Result';

  @override
  String get phaseVillagePowerLoss => 'Power Loss';

  @override
  String get phaseServanteDevouee => 'The Devoted Servant';

  @override
  String get phaseBoucEmissaire => 'The Scapegoat';

  @override
  String get phaseIdiotduvillageCivicRightLoss => 'Loss of Civic Rights';

  @override
  String get phaseEndGame => 'Game Over';

  @override
  String get mayorElectionDoubleVoiceExplain =>
      'Their vote will count twice in village votes.';

  @override
  String get voteModeCollectiveButton => 'Vote by show of hands';

  @override
  String get voteModeSecretButton => 'Vote in secret';

  @override
  String get collectiveVoteMayorInstruction =>
      'Vote all together, then select the player elected mayor.';

  @override
  String get collectiveVoteVillageInstruction =>
      'Vote all together, then select the player who received the most votes.';

  @override
  String get collectiveVoteSelectPlayer => 'Select a player';

  @override
  String collectiveVoteMayorDoubleVoice(String name) {
    return '$name is the mayor: their vote counts twice.';
  }

  @override
  String collectiveVoteCorbeauCurse(String name) {
    return 'The Raven has designated $name: 2 extra votes against them.';
  }

  @override
  String collectiveVoteCannotVote(String name) {
    return '$name has lost the right to vote.';
  }

  @override
  String collectiveVoteConfirmMayorButton(String name) {
    return 'Confirm: $name is elected mayor';
  }

  @override
  String collectiveVoteConfirmEliminationButton(String name) {
    return 'Confirm: $name is eliminated';
  }

  @override
  String get narrationNightFalls => 'Night falls on the village';

  @override
  String get narrationDayBreaks => 'Day breaks over the village';

  @override
  String get narrationLoversReveal =>
      'The Lovers will now discover each other. The phone will go around the table: when it reaches your hands, open your eyes, read your secret message, hand the phone to the player shown, then go back to sleep.';

  @override
  String get narrationWakeVoleur => 'The Thief wakes up.';

  @override
  String get narrationSleepVoleur => 'The Thief goes back to sleep.';

  @override
  String get narrationWakeCupidon => 'Cupid wakes up.';

  @override
  String get narrationSleepCupidon => 'Cupid goes back to sleep.';

  @override
  String get narrationWakeEnfantSauvage => 'The Wild Child wakes up.';

  @override
  String get narrationSleepEnfantSauvage =>
      'The Wild Child goes back to sleep.';

  @override
  String get narrationWakeSalvateur => 'The Bodyguard wakes up.';

  @override
  String get narrationSleepSalvateur => 'The Bodyguard goes back to sleep.';

  @override
  String get narrationWakeVoyante => 'The Seer wakes up.';

  @override
  String get narrationSleepVoyante => 'The Seer goes back to sleep.';

  @override
  String get narrationWakeLoups => 'The Werewolves wake up.';

  @override
  String get narrationSleepLoups => 'The Werewolves go back to sleep.';

  @override
  String get narrationWakeLoupBlanc => 'The White Werewolf wakes up.';

  @override
  String get narrationSleepLoupBlanc =>
      'The White Werewolf goes back to sleep.';

  @override
  String get narrationWakeGrandMechantLoup => 'The Big Bad Wolf wakes up.';

  @override
  String get narrationSleepGrandMechantLoup =>
      'The Big Bad Wolf goes back to sleep.';

  @override
  String get narrationWakeInfectPereDesLoups =>
      'The Vile Father of Wolves wakes up.';

  @override
  String get narrationSleepInfectPereDesLoups =>
      'The Vile Father of Wolves goes back to sleep.';

  @override
  String get narrationWakeRenard => 'The Fox wakes up.';

  @override
  String get narrationSleepRenard => 'The Fox goes back to sleep.';

  @override
  String get narrationWakeCorbeau => 'The Raven wakes up.';

  @override
  String get narrationSleepCorbeau => 'The Raven goes back to sleep.';

  @override
  String get narrationWakeSorciere => 'The Witch wakes up.';

  @override
  String get narrationSleepSorciere => 'The Witch goes back to sleep.';

  @override
  String get settingFakeTurnsForPowerlessRolesLabel =>
      'Call roles that lost their power';

  @override
  String get settingFakeTurnsForPowerlessRolesDescription =>
      'If on, like a real game master, the narrator still calls the Witch with no potion left, the Fox who lost his sense of smell, the Accursed Wolf-Father who already infected someone or the Big Bad Wolf who lost his power: they wake up for a few seconds for nothing. Otherwise their silence would give away that their power is gone.';

  @override
  String get settingRevealDeathCauseLabel => 'Announce how players died';

  @override
  String get settingRevealDeathCauseDescription =>
      'If on, each death announcement tells how the player died (devoured by the Werewolves, poisoned by the Witch...). Otherwise only their name and role are revealed.';

  @override
  String get settingNarratorShowScriptLabel => 'Lines to say';

  @override
  String get settingNarratorShowScriptDescription =>
      'If on, the screens of a game with a narrator also show the lines to say out loud (“The Seer wakes up.”...). Off by default: the narrator knows what to do.';

  @override
  String get settingCategoryNight => 'Night and announcements';

  @override
  String get settingCategoryWolves => 'Werewolves';

  @override
  String get settingCategoryWitch => 'Witch';

  @override
  String get settingCategoryHunter => 'Hunter';

  @override
  String get settingCategoryVote => 'Village votes';

  @override
  String get settingCategoryOtherRoles => 'Other roles';

  @override
  String get settingCategoryNarrator => 'Game with a narrator';

  @override
  String get settingsInGameNotice =>
      'Game in progress: only options marked ⚡ apply right away. The others will only take effect next game.';

  @override
  String settingsNextGameWarning(String label) {
    return '“$label” will apply from the next game.';
  }

  @override
  String get settingsLiveInGameTooltip =>
      'Applies right away to the current game';

  @override
  String settingsChangeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Settings changed $count times during this game',
      one: 'Settings changed once during this game',
      zero: 'No settings changed during this game',
    );
    return '$_temp0';
  }

  @override
  String get settingsResetRulesButton => 'Restore default rules';

  @override
  String get settingsResetRulesDialogTitle => 'Restore the rules?';

  @override
  String get settingsResetRulesDialogMessage =>
      'Every rule goes back to its default value. Language and sound are unchanged.';

  @override
  String get settingsResetRulesConfirmLabel => 'Restore';

  @override
  String get settingsSoundMusicVolumeLabel => 'Music volume';

  @override
  String get settingsSoundSfxVolumeLabel => 'Sound effects volume';

  @override
  String get settingsSoundSfxDescription =>
      'Wolves howling as they wake up, rooster at daybreak. At zero, they are off.';

  @override
  String get settingsLanguageSystemShort => 'Phone';

  @override
  String get fakeTurnInstruction =>
      'Act as if you were playing: keep your eyes open for a few seconds. The narrator will tell you when to go back to sleep.';

  @override
  String get fakeTurnSorciereNoPotion => 'You have used both your potions.';

  @override
  String get fakeTurnSorciereCannotPlay =>
      'Tonight, you cannot use your potions.';

  @override
  String get fakeTurnRenard => 'You have lost your sense of smell.';

  @override
  String get fakeTurnInfectPereDesLoups =>
      'You have already used your infection power.';

  @override
  String get fakeTurnGrandMechantLoup =>
      'A member of the pack has died: you can no longer devour a second victim.';

  @override
  String get fakeTurnWaitButton => 'Wait...';

  @override
  String get gameRolesTooltip => 'Roles in this game';

  @override
  String get gameRolesSheetTitle => 'Roles in this game';

  @override
  String get gameRolesSheetIntro =>
      'Every card in this game. A card is out of play once its player\'s death reveals it.';

  @override
  String gameRolesRemaining(int remaining, int total) {
    return '$remaining / $total in play';
  }

  @override
  String get gameRolesNoneLeft => 'Out of play';

  @override
  String get gameProgressEventsTitle => 'What happened';

  @override
  String get gameProgressStepsTitle => 'Steps';

  @override
  String gameEventDeath(String name, String role) {
    return '$name ($role) died';
  }

  @override
  String gameEventDeathWithCause(String name, String role, String cause) {
    return '$name ($role): $cause';
  }

  @override
  String gameEventMayorElected(String name) {
    return '$name is elected mayor';
  }

  @override
  String gameEventMayorSuccession(String name) {
    return '$name succeeds the mayor';
  }

  @override
  String gameEventVillageVote(String name) {
    return 'The village points at $name';
  }

  @override
  String get gameEventNobodyEliminated => 'The village eliminates nobody';

  @override
  String gameEventIdiotSpared(String name) {
    return '$name turns out to be the Village Idiot and survives';
  }

  @override
  String gameEventVotes(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count votes',
      one: '1 vote',
    );
    return '$name: $_temp0';
  }

  @override
  String get gameEventNone => 'No death, no election.';

  @override
  String roleSelectionCampCardCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cards',
      one: '1 card',
      zero: 'no cards',
    );
    return '$_temp0';
  }

  @override
  String get narratorGameButton => 'Game with a narrator';

  @override
  String get narratorGameTitle => 'Game with a narrator';

  @override
  String get narratorModeExplanation =>
      'Someone runs the game without playing and keeps the phone: it shows them every step, remembers each player\'s card and lets you play a real Cupid. Only count the players here, not the narrator.';

  @override
  String get narratorPlayerNamesInstruction =>
      'Enter each player\'s name, without the narrator, in the order they sit around the table.';

  @override
  String get narratorRecordCardsButton => 'Record the cards';

  @override
  String get narratorCardsTitle => 'Players\' cards';

  @override
  String get narratorCardsInstruction =>
      'Deal the cards, then tap each player\'s name to record theirs. No cards? The phone can draw them at random.';

  @override
  String narratorCardsProgress(int done, int total) {
    return '$done / $total cards recorded';
  }

  @override
  String get narratorCardsChoose => 'Choose their card';

  @override
  String get narratorCardsDrawButton => 'Draw at random';

  @override
  String get narratorCardsClearTooltip => 'Clear all cards';

  @override
  String get narratorCardsTableHint =>
      'The 2 cards left over go in the middle of the table, for the Thief.';

  @override
  String narratorCardsTableCards(String cards) {
    return 'In the middle of the table: $cards';
  }

  @override
  String narratorCardsPickerTitle(String name) {
    return '$name\'s card';
  }

  @override
  String narratorCardsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count left',
      one: '1 left',
      zero: 'None left',
    );
    return '$_temp0';
  }

  @override
  String get narratorCardsRemoveCard => 'Remove their card';

  @override
  String get narratorStartGameButton => 'Start the game';

  @override
  String get narratorRevealOnPhoneButton =>
      'Show each player their role on the phone';

  @override
  String get narratorHandBackTitle => 'Give the phone back to the narrator';

  @override
  String get narratorHandBackBody =>
      'Everyone knows their role. From now on, only the narrator looks at the screen.';

  @override
  String get narratorHandBackConfirmButton => 'I am the narrator';

  @override
  String get narratorStartNightButton => 'Start the night';

  @override
  String get narratorPlayersIntro =>
      'For the narrator only: each player\'s card, in seating order, and what the village does not know yet.';

  @override
  String narratorShowTo(String name) {
    return 'Show to: $name';
  }

  @override
  String get narratorNobody => 'Nobody: this role is dead or not in play.';

  @override
  String get narratorSayLabel => 'Say';

  @override
  String narratorQuote(String line) {
    return '“$line”';
  }

  @override
  String narratorConcernedPlayers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Players concerned',
      one: 'Player concerned',
    );
    return '$_temp0';
  }

  @override
  String get narratorNightIntroInstruction =>
      'Ask the whole village to close their eyes, then continue.';

  @override
  String get narratorLoversScript =>
      'I will touch the shoulders of the two Lovers. Open your eyes, recognise each other, then go back to sleep.';

  @override
  String get narratorLoversInstruction =>
      'Touch the shoulders of the two Lovers below. Wait until they have recognised each other and gone back to sleep.';

  @override
  String get narratorLoversDoneButton => 'The Lovers are asleep again';

  @override
  String get narratorFakeTurnInstruction =>
      'Call them anyway, so nobody guesses they have nothing left to do. Let a few seconds pass before putting them back to sleep.';

  @override
  String get narratorBadgeDead => 'Dead';

  @override
  String get narratorBadgeMayor => 'Mayor';

  @override
  String narratorBadgeLover(String name) {
    return 'In love with $name';
  }

  @override
  String get narratorBadgeInfected => 'Infected';

  @override
  String narratorBadgeWildChildModel(String name) {
    return '$name\'s role model';
  }

  @override
  String get narratorBadgeProtected => 'Bodyguard\'s last protégé';

  @override
  String get narratorBadgeCursed => 'Cursed by the Raven';

  @override
  String get narratorBadgeNoVote => 'Can no longer vote';

  @override
  String narratorFormerRole(String role) {
    return 'formerly $role';
  }

  @override
  String narratorCardLabel(String role) {
    return 'card: $role';
  }
}
