fx_version 'cerulean'
game 'gta5'
lua54 'yes'
author 'Marz Scripts'
version '1.0.0'
description 'Secret Weapon Unpackaging System with support for ox_inventory, ESX, and QBCore'

shared_scripts {
    'config.lua'
}

client_scripts {
    'client.lua'
}

server_scripts {
    'server.lua'
}

-- The script supports multiple frameworks but will use ox_inventory by default
-- Change Config.Framework in config.lua to use 'esx' or 'qb' instead
dependencies {
    'ox_inventory', -- Optional depending on framework setting
    'ox_lib' -- Optional for enhanced notifications
}

escrow_ignore {
    'config.lua' 
}