"""Static regression checks for the USA tree, ballot, portraits and calendar. Python 3.9+."""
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
        if name.startswith('GFX_goal_'):
            assert (w, h) == (92, 82), file
        if name.startswith('GFX_DOCUS_photo'):
            assert (w, h) == (156, 210), file
    for name in re.findall(r'GFX_(?:DOCUS|goal_DOCUS)_\w+', gui + src + news):
        assert name in sprites, name
    for pic in re.findall(r'picture = (DOCUS_\w+)', ideas):
        assert 'GFX_idea_' + pic in sprites, pic
    for key in re.findall(r'\b(?:text|buttonText|pdx_tooltip|localization_key|tooltip|custom_effect_tooltip|title|desc|name) = "?(DOCUS_\w+|docus\.\d+\.\w+)', gui + texts + src + news):
        assert key in keys, key
    for loc in re.findall(r'\[(GetDocUS\w+)\]', labels):
        assert 'name = ' + loc in texts, loc
    for btn in entries(gui, 'buttonType'):
        assert get(btn, 'name') + '_click = {' in script
    assert 'docus_open_panel = yes' in read('common/decisions/docus_1992.txt')
    focuses = list(entries(src, 'focus'))
    nodes = {get(body, 'id'): body for body in focuses}
    assert len(nodes) == len(focuses) == 56
    coords = {(int(get(b, 'x')), int(get(b, 'y'))) for b in focuses}
    assert len(coords) == len(nodes)
    for x, y in coords:
        assert (x+1, y) not in coords, (x, y)
    for k in list(nodes) + re.findall(r'^        (DOCUS_\w+) = \{', ideas, re.M):
        assert k in keys and k+'_desc' in keys, k
    prereqs = {k: set(re.findall(r'focus = (DOCUS_\w+)', body)) for k, body in nodes.items()}
    assert {k for k, v in prereqs.items() if not v} == {'DOCUS_union', 'DOCUS_oath'}
    choices = ['bush', 'buchanan', 'clinton', 'brown', 'perot']
    for i, candidate in enumerate(choices, 1):
        assert f'docus_pick_{candidate}_click = {{ set_variable = {{ docus_draft = {i} }} }}' in script
        assert f'docus_mark_{candidate}_visible = {{ check_variable = {{ docus_draft = {i} }} }}' in script
        flag = 'has_country_flag = docus_won_' + candidate
        assert calendar.count('set_country_flag = docus_won_' + candidate) == 1
        assert 'add_ideas = DOCUS_term_' + candidate in calendar
        reachable = {'DOCUS_oath'}
        for k, body in nodes.items():
            if get(body, 'y') in ('0','1','2','3','4','5','7'):
                continue
            if 'docus_won_' in body and flag not in body:
                continue
            if prereqs[k] <= reachable:
                reachable.add(k)
        assert len(reachable) == 8, (candidate, reachable)
    tech = read('common/technologies/doc_tech.txt')
    for category in re.findall(r'category = (\w+)', src):
        assert re.search(r'categories = \{[^}]*\b'+category+r'\b', tech), category
    print(f'USA OK: {len(nodes)} focuses, {len(choices)} paths, {len(sprites)} sprites, {len(keys)} localisation keys')


if __name__ == '__main__':
    main()
