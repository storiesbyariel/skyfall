"""Adapt the fork's GUI target in a temporary copy for the 26 SDK."""
from pathlib import Path

def change(file, before, after):
    path = Path('Sources') / (file + '.swift')
    text = path.read_text()
    if before not in text:
        raise ValueError(f'Unexpected source in {path}')
    path.write_text(text.replace(before, after))

def span(file, start, end, replacement):
    path = Path('Sources') / (file + '.swift')
    text = path.read_text()
    i = text.index(start)
    j = text.index(end, i)
    path.write_text(text[:i] + replacement + text[j:])

change('SkyfallApp/Updates', 'import AppUpdater\n', '')
span('SkyfallApp/Updates', '        let updater = AppUpdater(', '    static var checksAutomatically',
     '        UpdateModel { nil }\n    }\n\n')
change('SkyfallApp/App', 'updater.startAutomaticChecks { UpdateModel.checksAutomatically }',
       '// Local build skips model update polling.')
span('SkyfallOnboarding/DownloadManager', '        guard let sourceURL = URL(string: artifact.url)',
     '    private func verifyStaged(', '        throw URLError(.notConnectedToInternet)\n    }\n\n')
change('SkyfallApp/CardMorph', 'extension EnvironmentValues {',
       'private struct CardProgressKey: EnvironmentKey { static let defaultValue = 1.0 }\n\nextension EnvironmentValues {')
change('SkyfallApp/CardMorph', '@Entry var cardProgress: Double = 1', '''var cardProgress: Double {
        get { self[CardProgressKey.self] }
        set { self[CardProgressKey.self] = newValue }
    }''')
for name in ('change', 'keep'):
    change('SkyfallApp/SettingsSections', f'set: {name}))', f'set: {{ value in {name}(value) }}))')
change('SkyfallApp/SherpaTtsPlayback', 'try audio.connectNode(', 'audio.connect(')
change('SkyfallApp/SherpaTtsPlayback', 'try player.playAudio()', 'player.play()')
for target, file in [('SkyfallOnboarding','OnboardingView'), ('SkyfallL10n','L10n'), ('SkyfallL10n','UILanguage')]:
    change(f'{target}/{file}', 'Bundle.module',
           f'(Bundle(url: Bundle.main.resourceURL!.appendingPathComponent("skyfall_{target}.bundle")) ?? Bundle.module)')
