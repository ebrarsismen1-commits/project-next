import 'package:flutter/material.dart';

/// Every icon a screen shows, by meaning (D-074 prep). Screens use `LvIcons.x`, never `Icons.*`, so a new
/// icon set is swapped here only. Today each entry is the Material icon the screen used before (pixel-identical).
abstract final class LvIcons {
  static const IconData activityOther = Icons.bolt_rounded;
  static const IconData add = Icons.add_rounded;
  static const IconData apple = Icons.apple;
  static const IconData back = Icons.chevron_left_rounded;
  static const IconData badge = Icons.workspace_premium_rounded;
  static const IconData calendar = Icons.calendar_month_rounded;
  static const IconData challenge = Icons.flag_rounded;
  static const IconData challengeOutline = Icons.flag_outlined;
  static const IconData check = Icons.check_rounded;
  static const IconData checkCircle = Icons.check_circle_rounded;
  static const IconData close = Icons.close_rounded;
  static const IconData consents = Icons.verified_user_outlined;
  static const IconData crew = Icons.groups_rounded;
  static const IconData download = Icons.download_rounded;
  static const IconData event = Icons.event_rounded;
  static const IconData forward = Icons.chevron_right_rounded;
  static const IconData fuel = Icons.restaurant_rounded;
  static const IconData fuelOutline = Icons.restaurant_outlined;
  static const IconData google = Icons.g_mobiledata;
  static const IconData health = Icons.favorite_rounded;
  static const IconData home = Icons.home_rounded;
  static const IconData homeOutline = Icons.home_outlined;
  static const IconData intensity = Icons.speed_rounded;
  static const IconData invite = Icons.person_add_alt_rounded;
  static const IconData minus = Icons.remove_rounded;
  static const IconData minutes = Icons.timer_outlined;
  static const IconData more = Icons.more_horiz_rounded;
  static const IconData private = Icons.lock_outline_rounded;
  static const IconData profile = Icons.person_rounded;
  static const IconData profileOutline = Icons.person_outline_rounded;
  static const IconData radioOff = Icons.radio_button_unchecked_rounded;
  static const IconData radioOn = Icons.radio_button_checked_rounded;
  static const IconData recurring = Icons.event_repeat_rounded;
  static const IconData restore = Icons.restore_rounded;
  static const IconData search = Icons.search_rounded;
  static const IconData sportCycle = Icons.directions_bike_rounded;
  static const IconData sportMindBody = Icons.self_improvement_rounded;
  static const IconData sportRun = Icons.directions_run_rounded;
  static const IconData sportStrength = Icons.fitness_center_rounded;
  static const IconData sportSwim = Icons.pool_rounded;
  static const IconData sportTeam = Icons.sports_soccer_rounded;
  static const IconData sportWalk = Icons.directions_walk_rounded;
  static const IconData stepDown = Icons.remove_circle_outline_rounded;
  static const IconData stepUp = Icons.add_circle_outline_rounded;
  static const IconData timezone = Icons.public_rounded;
  static const IconData trackOutline = Icons.directions_run_outlined;
}
