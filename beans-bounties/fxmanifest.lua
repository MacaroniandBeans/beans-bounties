fx_version 'cerulean'
game 'gta5'

author 'Beans'
description 'Bounty Hunting'
version '1.0.0'

dependencies {
    'ox_target',
    'ox_inventory',
    'ox_lib'
}

shared_scripts {
    '@ox_lib/init.lua',
    'config.lua'
}

client_scripts {
    'client/client.lua'
}

server_scripts {
    'server/server.lua'
}

lua54 'yes'
