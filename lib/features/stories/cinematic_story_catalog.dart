/// Exact, offline-only mapping from the existing canonical 24 story IDs.
abstract final class CinematicStoryCatalog {
  static const files = <String, String>{
    'story_bear_friendship': '01.mp4',
    'story_golden_butterfly': '02.mp4',
    'story_peach_seed': '03.mp4',
    'story_squirrel_walnuts': '04.mp4',
    'story_forest_party': '05.mp4',
    'story_duck_swim': '06.mp4',
    'story_singer_bird': '07.mp4',
    'story_diamond_planet': '08.mp4',
    'story_raindrop_rose': '09.mp4',
    'story_turtle_race': '10.mp4',
    'story_bear_hug': '11.mp4',
    'story_firefly_light': '12.mp4',
    'story_grandma_garden': '13.mp4',
    'story_lost_balloon': '14.mp4',
    'story_turtle_school': '15.mp4',
    'story_carrot_share': '16.mp4',
    'story_star_fishing': '17.mp4',
    'story_kite_tree': '18.mp4',
    'story_sheep_count': '19.mp4',
    'story_bread_market': '20.mp4',
    'story_crossing_duck': '21.mp4',
    'story_sleepy_moon': '22.mp4',
    'story_doctor_visit': '23.mp4',
    'story_sharing_umbrella': '24.mp4',
  };

  static String? assetFor(String id) {
    final file = files[id];
    return file == null ? null : 'assets/cinematic_stories/$file';
  }
}
