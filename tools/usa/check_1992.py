"""Static regression checks for the USA tree, ballot, portraits and calendar. Python 3.9+."""
from datetime import date, timedelta
import re
import struct
import sys
from pathlib import Path

MOD = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).resolve().parents[2] / 'chaos_of_decade'


def read(path):
    raw = (MOD / path).read_bytes()
    if path.startswith(('common/', 'interface/')):
        assert not raw.startswith(b'\xef\xbb\xbf'), path
    if path.endswith('.yml'):
        assert raw.startswith(b'\xef\xbb\xbf'), path
    s = raw.decode('utf-8-sig')
    if not path.endswith('.yml'):
        depth = 0
        for token in re.findall(r'"[^"]*"|#[^\n]*|[{}]', s):
            depth += (token == '{') - (token == '}')
            assert depth >= 0, path
        assert not depth, path
    return s


def entries(s, key):
    for m in re.finditer(r'(?m)^\s*' + key + r'\s*=\s*\{', s):
        level = 1
        for end in range(m.end(), len(s)):
            level += (s[end] == '{') - (s[end] == '}')
            if level == 0:
                yield s[m.end():end]
                break


def get(s, key):
    return re.search(r'\b' + key + r'\s*=\s*"?(\w+)', s).group(1)


def main():
    src = read('common/national_focus/docus_1992.txt')
    gui = read('interface/docus_1992.gui')
    script = read('common/scripted_guis/docus_1992.txt')
    gfx = read('interface/docus_1992.gfx')
    ideas = read('common/ideas/docus_1992.txt')
    calendar = read('common/scripted_effects/docus_1992.txt')
    world = read('common/scripted_effects/docw_world.txt')
    news = read('events/docus_1992.txt')
    texts = read('common/scripted_localisation/docus_1992.txt')
    checks = read('common/scripted_triggers/docus_1992.txt')
    labels = read('localisation/russian/docus_1992_l_russian.yml')
    term = read('common/scripted_effects/docut_term.txt')
    rules = read('common/scripted_triggers/docut_term.txt')
    gfx += read('interface/docut_term.gfx')
    ideas += read('common/ideas/docut_term.txt')
    events = read('events/docut_term.txt')
    news += events
    texts += read('common/scripted_localisation/docut_term.txt')
    labels += read('localisation/russian/docut_term_l_russian.yml')
    desk = read('common/decisions/categories/docut_term.txt') + read('common/decisions/docut_term.txt')
    relations = read('common/opinion_modifiers/docut_term.txt')
    for path in (src, term, rules, calendar, news, texts, desk, ideas, relations):
        assert not re.search(r'=\s*\w+\s*=', path), 'Invalid assignment'
    assert world.count('docut_daily = yes') == 1
    assert world.index('docut_daily = yes') > world.index('docus_calendar = yes')
    assert 'docut_refresh_office = yes' in term and '1997.1.20' in term
    assert 'mark_focus_tree_layout_dirty = yes' in calendar and 'mark_focus_tree_layout_dirty' not in src
    assert 'docut_in_term = yes' in desk and desk.count('fire_only_once = yes') == 5
    refs = re.findall(r'country_event = \{ id = (docut\.\d+) ', src + term)
    declared = re.findall(r'^    id = (docut\.\d+)$', events, re.M)
    assert set(refs) == set(declared) and len(declared) == len(set(declared)) == 61
    assert len(re.findall(r'^        DOCUT_\w+ = \{', ideas, re.M)) == 30
    for spirit in re.findall(r'\b(?:add_ideas|remove_ideas|add_idea|remove_idea|idea) = (DOCUT_\w+)', src+term+news+desk):
        assert 'picture = ' + spirit + '\n' in ideas, spirit
    for modifier in re.findall(r'modifier = (DOCUT_\w+)', src + news):
        assert modifier+' = {' in relations
    keys = re.findall(r'^ (\S+):0 "', labels, re.M)
    assert len(keys) == len(set(keys))
    assert 'original_tag = USA' in src
    assert 'original_tag = USA' not in read('common/national_focus/cod_bookmark.txt')
    assert 'DOC_NO_CONTENT' not in read('history/countries/USA - DOC1991.txt')
    assert 'docgulf_tick = yes' in world and world.count('docus_calendar = yes') == 1
    assert 'promote_character' not in world and 'docus_campaign_active = yes' in script
    assert 'date < 1992.11.3' in checks and 'date < 1993.1.20' in calendar
    sprites = dict(re.findall(r'name = "(GFX_\w+)" texturefile = "([^"]+)"', gfx))
    for name, file in sprites.items():
        data = (MOD / file).read_bytes()
        assert data[:4] == b'DDS ', file
        h, w = struct.unpack_from('<II', data, 12)
        if name.startswith('GFX_idea_DOCUT_'):
            assert (w, h) == (64, 64), file
        if name.startswith('GFX_DOCUT_scene_'):
            assert (w, h) == (204, 165), file
        if 'DOCUT_' in name:
            assert len(data) == 128 + w*h*4, file
        if name.startswith('GFX_goal_'):
            assert (w, h) == (92, 82), file
        if name.startswith('GFX_DOCUS_photo'):
            assert (w, h) == (156, 210), file
    for name in re.findall(r'GFX_(?:DOCU[ST]|goal_DOCU[ST])_\w+', gui + src + news):
        assert name in sprites, name
    for pic in re.findall(r'picture = (DOCU[ST]_\w+)', ideas):
        assert 'GFX_idea_' + pic in sprites, pic
    for key in re.findall(r'\b(?:text|buttonText|pdx_tooltip|localization_key|tooltip|custom_effect_tooltip|title|desc|name) = "?(DOCU[ST]_\w+|docu[st]\.\d+\.\w+)', gui + texts + src + news + term + desk):
        assert key in keys, key
    for loc in re.findall(r'\[(GetDoc(?:US|ut)\w+)\]', labels):
        assert 'name = ' + loc in texts, loc
    for btn in entries(gui, 'buttonType'):
        assert get(btn, 'name') + '_click = {' in script
    assert 'docus_open_panel = yes' in read('common/decisions/docus_1992.txt')
    focuses = list(entries(src, 'focus'))
    nodes = {get(body, 'id'): body for body in focuses}
    assert len(nodes) == len(focuses) == 176
    assert all(get(b, 'icon') + '_shine' in sprites for b in focuses)
    for k in list(nodes) + re.findall(r'^        (DOCU[ST]_\w+) = \{', ideas, re.M) + re.findall(r'^(?:    )?(DOCUT_\w+) = \{', desk, re.M):
        assert k in keys and k+'_desc' in keys, k
    prereqs = {k: set(re.findall(r'focus = (DOCU[ST]_\w+)', body)) for k, body in nodes.items()}
    assert {k for k, v in prereqs.items() if not v} == {'DOCUS_union', 'DOCUS_oath'}
    assert 'mutually_exclusive' not in src
    assert src.count('allow_branch =') == 7
    assert 'allow_branch = { NOT = { has_global_flag = docw_day_inauguration } }' in nodes['DOCUS_union']
    assert 'allow_branch = { has_global_flag = docw_day_inauguration }' in nodes['DOCUS_oath']

    # Administrations share coordinates. Only one layout is visible at a time.
    def layout(root, candidate=None):
        visible = {root}
        flag = 'has_country_flag = docut_admin_' + str(candidate)
        while True:
            more = {k for k, p in prereqs.items() if p and p <= visible
                    and ('allow_branch' not in nodes[k] or flag in nodes[k])}
            if more <= visible:
                break
            visible |= more
        coords = {(int(get(nodes[k], 'x')), int(get(nodes[k], 'y'))) for k in visible}
        assert len(coords) == len(visible), candidate
        for x, y in coords:
            assert (x+1, y) not in coords, (candidate, x, y)
        return visible

    def earliest(k):
        opening = re.search(r'date < (\d+)\.(\d+)\.(\d+)', nodes[k])
        return date(*map(int, opening.groups())) if opening else date.min

    intro = layout('DOCUS_union')
    assert len(intro) == 20
    assert layout('DOCUS_oath') == {'DOCUS_oath'}
    all_visible = set(intro)
    choices = ['bush', 'buchanan', 'clinton', 'brown', 'perot']
    leads = ['second', 'bell', 'rock', 'bear', 'texas']
    for i, candidate in enumerate(choices, 1):
        assert f'docus_pick_{candidate}_click = {{ set_variable = {{ docus_draft = {i} }} }}' in script
        assert f'docus_mark_{candidate}_visible = {{ check_variable = {{ docus_draft = {i} }} }}' in script
        assert calendar.count('set_country_flag = docus_won_' + candidate) == 1
        assert 'add_ideas = DOCUS_term_' + candidate in calendar
        assert 'set_country_flag = docut_admin_' + candidate in calendar
        assert 'set_country_flag = docut_admin_' + candidate in term
        visible = layout('DOCUS_oath', candidate)
        assert len(visible) == 32 and not (visible & (all_visible - {'DOCUS_oath'}))
        all_visible |= visible
        lead = 'DOCUS_' + leads[i-1]
        assert f'allow_branch = {{ has_global_flag = docw_day_inauguration has_country_flag = docut_admin_{candidate} }}' in nodes[lead]
        for k in visible - {'DOCUS_oath'}:
            assert 'has_country_flag = docut_admin_' + candidate in nodes[k]
            assert 'cancel_if_invalid = yes' in nodes[k]
        for track in ('jobs', 'world', 'defense', 'home'):
            path = [lead] + [f'DOCUT_{candidate}_{track}_{n}' for n in range(1,7)]
            assert set(path) <= visible
            assert path[6] in rules
            for j, parents in enumerate(((0,), (1,), (2,), (2,), (3,4), (5,)), 1):
                assert prereqs[path[j]] == {path[n] for n in parents}
                assert nodes[path[j]].count('prerequisite =') == len(parents)
                assert ('country_event =' in nodes[path[j]]) == (j in [2,6])
        # Focus costs are in days (FOCUS_POINT_DAYS = 1); the focuses have no calendar gates.
        today, done = date(1993, 1, 20), set()
        while done != visible:
            available = [k for k in visible - done if prereqs[k] <= done]
            assert available, candidate
            focus = min(available, key=lambda k: (earliest(k), k))
            today = max(today, earliest(focus)) + timedelta(days=int(get(nodes[focus], "cost")))
            done.add(focus)
        assert today < date(1997, 1, 20), (candidate, today)
    assert all_visible == set(nodes)
    tech = read('common/technologies/doc_tech.txt')
    for category in re.findall(r'category = (\w+)', src + news):
        assert re.search(r'categories = \{[^}]*\b'+category+r'\b', tech), category
    print(f'USA OK: {len(nodes)} focuses, {len(choices)} paths, {len(declared)} new events, {len(sprites)} sprites, {len(keys)} localisation keys')


if __name__ == '__main__':
    main()
