# Aircraft and ship designs (tools/tech/make_techtree.ps1). Start designs go to history/countries (only those whose
# technology the country has on 1 January 1991, so no Su-57 or F-35 in 1991); research designs are created by the
# technology when it is researched later, with the name of the country's bloc. Planes need By Blood Alone, ships
# Man the Guns, as in the vanilla history files.

# Module sets: type, DLC and modules (slot = module).
$Kinds = @{
    f2      = @{ type = 'small_plane_airframe_5'; dlc = 'bba'; m = 'fixed_main_weapon_slot = aircraft_cannon_2_1x|engine_type_slot = jet_engine_axial_1x|special_type_slot_1 = air_air_radar_1|special_type_slot_2 = drop_tanks' }
    f3      = @{ type = 'small_plane_airframe_5'; dlc = 'bba'; m = 'fixed_main_weapon_slot = aircraft_cannon_2_1x|fixed_auxiliary_weapon_slot_1 = large_aircraft_cannon_1x|engine_type_slot = jet_engine_axial_1x|special_type_slot_1 = air_air_radar_2|special_type_slot_2 = drop_tanks' }
    f4      = @{ type = 'small_plane_airframe_5'; dlc = 'bba'; m = 'fixed_main_weapon_slot = aircraft_cannon_2_2x|fixed_auxiliary_weapon_slot_1 = large_aircraft_cannon_1x|fixed_auxiliary_weapon_slot_2 = aircraft_cannon_2_1x|engine_type_slot = jet_engine_axial_2x|special_type_slot_1 = air_air_radar_2|special_type_slot_2 = drop_tanks|special_type_slot_3 = fuel_tanks_small' }
    f4l     = @{ type = 'small_plane_airframe_5'; dlc = 'bba'; m = 'fixed_main_weapon_slot = aircraft_cannon_2_2x|fixed_auxiliary_weapon_slot_1 = large_aircraft_cannon_1x|engine_type_slot = jet_engine_axial_1x|special_type_slot_1 = air_air_radar_2|special_type_slot_2 = drop_tanks|special_type_slot_3 = fuel_tanks_small' }
    f5      = @{ type = 'small_plane_airframe_5'; dlc = 'bba'; m = 'fixed_main_weapon_slot = aircraft_cannon_2_2x|fixed_auxiliary_weapon_slot_1 = large_aircraft_cannon_1x|fixed_auxiliary_weapon_slot_2 = large_aircraft_cannon_1x|engine_type_slot = jet_engine_axial_2x|special_type_slot_1 = air_air_radar_2|special_type_slot_2 = self_sealing_fuel_tanks_small|special_type_slot_3 = fuel_tanks_small|special_type_slot_4 = drop_tanks' }
    cas     = @{ type = 'small_plane_cas_airframe_5'; dlc = 'bba'; m = 'fixed_main_weapon_slot = tank_buster_2|fixed_auxiliary_weapon_slot_1 = rocket_rails|fixed_auxiliary_weapon_slot_2 = heavy_bomb_locks|engine_type_slot = jet_engine_axial_2x|special_type_slot_1 = armor_plate_small' }
    strike  = @{ type = 'medium_plane_airframe_4'; dlc = 'bba'; m = 'fixed_main_weapon_slot = medium_bomb_bay|fixed_auxiliary_weapon_slot_1 = rocket_rails|fixed_auxiliary_weapon_slot_2 = aircraft_cannon_2_1x|engine_type_slot = jet_engine_axial_2x|special_type_slot_1 = radio_navigation_2|special_type_slot_2 = bomb_sights_2' }
    strat   = @{ type = 'large_plane_airframe_4'; dlc = 'bba'; m = 'fixed_main_weapon_slot = large_bomb_bay|fixed_auxiliary_weapon_slot_1 = large_bomb_bay|fixed_auxiliary_weapon_slot_2 = large_bomb_bay|engine_type_slot = jet_engine_axial_4x|special_type_slot_1 = bomb_sights_2|special_type_slot_2 = radio_navigation_2|special_type_slot_3 = cannon_defense_turret' }
    navb    = @{ type = 'large_plane_maritime_patrol_plane_airframe_4'; dlc = 'bba'; m = 'fixed_main_weapon_slot = guided_anti_ship_missile|fixed_auxiliary_weapon_slot_1 = guided_anti_ship_missile|engine_type_slot = jet_engine_axial_4x|special_type_slot_1 = radio_navigation_2|special_type_slot_2 = bomb_sights_2' }
    cvf     = @{ type = 'cv_small_plane_airframe_4'; dlc = 'bba'; m = 'fixed_main_weapon_slot = aircraft_cannon_2_1x|fixed_auxiliary_weapon_slot_1 = large_aircraft_cannon_1x|engine_type_slot = jet_engine_axial_1x|special_type_slot_1 = air_air_radar_2|special_type_slot_2 = drop_tanks' }
    cvf2    = @{ type = 'cv_small_plane_airframe_4'; dlc = 'bba'; m = 'fixed_main_weapon_slot = aircraft_cannon_2_2x|fixed_auxiliary_weapon_slot_1 = large_aircraft_cannon_1x|engine_type_slot = jet_engine_axial_2x|special_type_slot_1 = air_air_radar_2|special_type_slot_2 = drop_tanks' }
    dd      = @{ type = 'ship_hull_light_4'; dlc = 'mtg'; m = 'fixed_ship_battery_slot = dp_light_battery_4|fixed_ship_anti_air_slot = ship_anti_air_4|fixed_ship_fire_control_system_slot = ship_fire_control_system_3|fixed_ship_radar_slot = ship_radar_3|fixed_ship_engine_slot = light_ship_engine_4|fixed_ship_torpedo_slot = ship_torpedo_4|front_1_custom_slot = ship_anti_air_4|mid_1_custom_slot = ship_torpedo_4|mid_2_custom_slot = ship_anti_air_4|rear_1_custom_slot = ship_depth_charge_4' }
    ff      = @{ type = 'ship_hull_light_4'; dlc = 'mtg'; m = 'fixed_ship_battery_slot = dp_light_battery_4|fixed_ship_anti_air_slot = ship_anti_air_4|fixed_ship_fire_control_system_slot = ship_fire_control_system_3|fixed_ship_radar_slot = ship_sonar_3|fixed_ship_engine_slot = light_ship_engine_4|fixed_ship_torpedo_slot = ship_torpedo_4|front_1_custom_slot = ship_depth_charge_4|mid_1_custom_slot = ship_torpedo_4|mid_2_custom_slot = ship_depth_charge_4|rear_1_custom_slot = ship_anti_air_4' }
    cg      = @{ type = 'ship_hull_cruiser_4'; dlc = 'mtg'; m = 'fixed_ship_battery_slot = ship_light_medium_battery_4|fixed_ship_anti_air_slot = ship_anti_air_4|fixed_ship_fire_control_system_slot = ship_fire_control_system_3|fixed_ship_radar_slot = ship_radar_3|fixed_ship_engine_slot = cruiser_ship_engine_4|fixed_ship_armor_slot = ship_armor_cruiser_4|fixed_ship_secondaries_slot = dp_ship_secondaries_4|front_1_custom_slot = ship_anti_air_4|mid_1_custom_slot = ship_torpedo_4|rear_1_custom_slot = ship_anti_air_4' }
    cv      = @{ type = 'ship_hull_carrier_3'; dlc = 'mtg'; m = 'fixed_ship_deck_slot_1 = ship_deck_space|fixed_ship_deck_slot_2 = ship_deck_space|fixed_ship_anti_air_slot = ship_anti_air_4|fixed_ship_radar_slot = ship_radar_3|fixed_ship_engine_slot = carrier_ship_engine_4|fixed_ship_secondaries_slot = dp_ship_secondaries_4|front_1_custom_slot = ship_deck_space|mid_1_custom_slot = ship_deck_space|mid_2_custom_slot = ship_deck_space|rear_1_custom_slot = ship_armor_carrier_deck' }
    ssk     = @{ type = 'ship_hull_submarine_4'; dlc = 'mtg'; m = 'fixed_ship_torpedo_slot = ship_torpedo_sub_4|fixed_ship_engine_slot = sub_ship_engine_4|front_1_custom_slot = ship_torpedo_sub_4|mid_1_custom_slot = ship_sub_snorkel_2' }
    ssn     = @{ type = 'ship_hull_nuclear_submarine'; dlc = 'mtg'; m = 'fixed_ship_torpedo_slot = ship_torpedo_sub_nuclear|fixed_ship_engine_slot = sub_ship_nuclear_engine_1|front_1_custom_slot = ship_torpedo_sub_4|mid_1_custom_slot = ship_anechoic_tile|rear_1_custom_slot = sub_missile_launcher|rear_2_custom_slot = ship_torpedo_sub_4' }
    ssbn    = @{ type = 'ship_hull_nuclear_submarine'; dlc = 'mtg'; m = 'fixed_ship_torpedo_slot = ship_torpedo_sub_nuclear|fixed_ship_engine_slot = sub_ship_nuclear_engine_1|front_1_custom_slot = ship_torpedo_sub_4|mid_1_custom_slot = ship_anechoic_tile|rear_1_custom_slot = slbm_launcher|rear_2_custom_slot = ship_torpedo_sub_4' }
}

# Start designs: who (bloc, or usa = the United States and the UN force), name, kind, the technology it needs.
$StartDesigns = @(
    @('soviet', 'МиГ-21бис', 'f2', 'doc_a_f2'), @('soviet', 'МиГ-23МЛ', 'f3', 'doc_a_f3'), @('soviet', 'МиГ-29', 'f4', 'doc_a_f4'), @('soviet', 'Су-27', 'f4', 'doc_a_f4')
    @('soviet', 'МиГ-31', 'f4', 'doc_a_f4'), @('soviet', 'Су-25', 'cas', 'doc_a_cas'), @('soviet', 'Су-24М', 'strike', 'doc_a_strike'), @('soviet', 'Ту-95МС', 'strat', 'doc_a_strat1')
    @('soviet', 'Ту-160', 'strat', 'doc_a_strat2'), @('soviet', 'Ту-22М3', 'navb', 'doc_a_mrb'), @('soviet', 'Як-38', 'cvf', 'doc_a_cv1')
    @('soviet', 'Проект 1135 «Буревестник»', 'ff', 'doc_n_ff1'), @('soviet', 'Проект 1155 «Удалой»', 'ff', 'doc_n_dd2'), @('soviet', 'Проект 956 «Современный»', 'dd', 'doc_n_dd2')
    @('soviet', 'Проект 1164 «Атлант»', 'cg', 'doc_n_cg2'), @('soviet', 'Проект 1144 «Орлан»', 'cg', 'doc_n_cgn'), @('soviet', 'Проект 1143.5 «Адмирал Кузнецов»', 'cv', 'doc_n_cv2')
    @('soviet', 'Проект 877 «Палтус»', 'ssk', 'doc_n_ssk1'), @('soviet', 'Проект 971 «Щука-Б»', 'ssn', 'doc_n_ssn2'), @('soviet', 'Проект 941 «Акула»', 'ssbn', 'doc_n_ssbn')
    @('usa', 'F-4E Phantom II', 'f3', 'doc_a_f3'), @('usa', 'F-15C Eagle', 'f4', 'doc_a_f4'), @('usa', 'F-16C Fighting Falcon', 'f4l', 'doc_a_f4'), @('usa', 'A-10A Thunderbolt II', 'cas', 'doc_a_cas')
    @('usa', 'F-111F Aardvark', 'strike', 'doc_a_strike'), @('usa', 'F-15E Strike Eagle', 'strike', 'doc_a_strike'), @('usa', 'B-52H Stratofortress', 'strat', 'doc_a_strat1'), @('usa', 'B-1B Lancer', 'strat', 'doc_a_strat2')
    @('usa', 'F-14A Tomcat', 'cvf2', 'doc_a_cv1'), @('usa', 'F/A-18C Hornet', 'cvf2', 'doc_a_cv2')
    @('usa', 'Oliver Hazard Perry class', 'ff', 'doc_n_ff1'), @('usa', 'Spruance class', 'dd', 'doc_n_dd2'), @('usa', 'Ticonderoga class', 'cg', 'doc_n_cg2'), @('usa', 'Virginia class', 'cg', 'doc_n_cgn')
    @('usa', 'Nimitz class', 'cv', 'doc_n_cv2'), @('usa', 'Los Angeles class', 'ssn', 'doc_n_ssn2'), @('usa', 'Ohio class', 'ssbn', 'doc_n_ssbn')
    @('west', 'F-5A Freedom Fighter', 'f2', 'doc_a_f2'), @('west', 'F-4 Phantom II', 'f3', 'doc_a_f3'), @('west', 'F-16A Fighting Falcon', 'f4l', 'doc_a_f4'), @('west', 'Mirage 2000', 'f4l', 'doc_a_f4')
    @('west', 'Tornado IDS', 'strike', 'doc_a_strike'), @('west', 'A-4 Skyhawk', 'cas', 'doc_a_cas')
    @('west', 'Эсминец УРО', 'dd', 'doc_n_dd1'), @('west', 'Фрегат', 'ff', 'doc_n_ff1'), @('west', 'Дизельная подводная лодка', 'ssk', 'doc_n_ssk1')
    @('east', 'МиГ-21МФ', 'f2', 'doc_a_f2'), @('east', 'МиГ-23МС', 'f3', 'doc_a_f3'), @('east', 'МиГ-29Б', 'f4', 'doc_a_f4'), @('east', 'Су-22М4', 'cas', 'doc_a_cas')
    @('east', 'Су-24МК', 'strike', 'doc_a_strike'), @('east', 'Ту-16', 'navb', 'doc_a_mrb')
    @('east', 'Проект 1159 «Ягуар»', 'ff', 'doc_n_ff1'), @('east', 'Эсминец проекта 61', 'dd', 'doc_n_dd1'), @('east', 'Проект 633', 'ssk', 'doc_n_ssk1')
)

# Research designs: technology -> kind, then Russian (the RSFSR and the Union), Western and the other names (ASCII: they
# go to common/technologies). An empty name means no design for that group.
$ResearchDesigns = [ordered]@{
    doc_a_f4       = @('f4', 'Su-27', 'F-15C Eagle', 'MiG-29B')
    doc_a_f45      = @('f4', 'Su-35S', 'F/A-18E Super Hornet', 'J-10A')
    doc_a_f5       = @('f5', 'Su-57', 'F-35A Lightning II', 'J-20')
    doc_a_cas      = @('cas', 'Su-25', 'A-10A Thunderbolt II', 'Su-22M4')
    doc_a_strike   = @('strike', 'Su-24M', 'Tornado IDS', 'Su-24MK')
    doc_a_standoff = @('strike', 'Su-34', 'F-15E Strike Eagle', 'JH-7A')
    doc_a_strat2   = @('strat', 'Tu-160', 'B-1B Lancer', '')
    doc_a_stealthb = @('strat', '', 'B-2 Spirit', '')
    doc_a_cv2      = @('cvf2', 'Su-33', 'F/A-18C Hornet', '')
    doc_a_cv3      = @('cvf2', 'MiG-29K', 'F-35C Lightning II', 'J-15')
    doc_n_dd2      = @('dd', 'Sovremenny class', 'Spruance class', 'Type 051')
    doc_n_aegis    = @('dd', 'Admiral Chabanenko', 'Arleigh Burke class', 'Type 052C')
    doc_n_stealth  = @('ff', 'Steregushchiy class', 'La Fayette class', 'Type 054')
    doc_n_ff3      = @('ff', 'Admiral Gorshkov class', 'FREMM class', 'Type 054A')
    doc_n_cg2      = @('cg', 'Slava class', 'Ticonderoga class', '')
    doc_n_cv2      = @('cv', 'Admiral Kuznetsov class', 'Nimitz class', '')
    doc_n_cv3      = @('cv', '', 'Gerald R. Ford class', 'Type 003')
    doc_n_ssn2     = @('ssn', 'Akula class', 'Los Angeles class', '')
    doc_n_aip      = @('ssk', 'Lada class', 'Type 212', 'Type 039A')
    doc_n_ssn3     = @('ssn', 'Yasen class', 'Virginia class SSN', 'Type 093')
    doc_n_ssbn     = @('ssbn', 'Delta class', 'Lafayette class', '')
}
