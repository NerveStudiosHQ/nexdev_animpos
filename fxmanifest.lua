fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'nex_animpos'
author 'NEX.dev (donk & wreckz)'
description 'Standalone animation positioning - freely place your character anywhere with no collision snapping.'
version '1.0.0'

shared_scripts {
    '@ox_lib/init.lua',
    'shared/config.lua',
}

client_scripts {
    'client/ui.lua',
    'client/camera.lua',
    'client/main.lua',
}

server_scripts {
    'server/version_check.lua',
}

ui_page 'web/dist/index.html'

files {
    'locales/*.json',
    'web/dist/index.html',
    'web/dist/**/*',
}

dependencies {
    'ox_lib',
}

escrow_ignore {
    'shared/config.lua'
}
