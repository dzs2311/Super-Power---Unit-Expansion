INSERT OR REPLACE INTO Audio_Sounds
		(SoundID,                                       Filename,                       LoadType)
VALUES	('SND_SELECT_SPUE_ORDER_SUPER_055',             '055_FirstSelect',              'DynamicResident'),
		('SND_BIRTH_SPUE_ORDER_SUPER_055',              '055_Select',                   'DynamicResident'),
		('SND_SELECT_SPUE_ORDER_KV2',             		'Kv2_FirstSelect',              'DynamicResident'),
		('SND_BIRTH_SPUE_ORDER_KV2',              		'Kv2_Select',                   'DynamicResident'),
		('SND_SELECT_SPUE_ORDER_SU47',             		'Berkut_FirstSelect',           'DynamicResident'),
		('SND_BIRTH_SPUE_ORDER_SU47',              		'Berkut_Select',                'DynamicResident'),
		('SND_SELECT_SPUE_NVOVRLORD',             		'OverLord_FirstSelect',         'DynamicResident'),
		('SND_BIRTH_SPUE_NVOVRLORD',              		'OverLord_Select',              'DynamicResident'),
		('SND_SELECT_SPUE_FREEDOM_HELICARRIER',         'HeliCarrier_FirstSelect',      'DynamicResident'),
		('SND_BIRTH_SPUE_FREEDOM_HELICARRIER',          'HeliCarrier_Select',           'DynamicResident'),
		('SND_SELECT_SPUE_AUTOCRACY_JUFORTRESSSHIP',    'Giga_FirstSelect',             'DynamicResident'),
		('SND_BIRTH_SPUE_AUTOCRACY_JUFORTRESSSHIP',     'Giga_Select',                  'DynamicResident');

INSERT OR REPLACE INTO Audio_2DSounds
		(ScriptID,                                      SoundID,                                  	SoundType,  MaxVolume,  MinVolume)
VALUES	('AS2D_SELECT_SPUE_ORDER_SUPER_055',            'SND_SELECT_SPUE_ORDER_SUPER_055',        	'GAME_SFX', 85,         85),
		('AS2D_BIRTH_SPUE_ORDER_SUPER_055',             'SND_BIRTH_SPUE_ORDER_SUPER_055',         	'GAME_SFX', 85,         85),
		('AS2D_SELECT_SPUE_ORDER_KV2',            		'SND_SELECT_SPUE_ORDER_KV2',           		'GAME_SFX', 85,         85),
		('AS2D_BIRTH_SPUE_ORDER_KV2',             		'SND_BIRTH_SPUE_ORDER_KV2',            		'GAME_SFX', 85,         85),
		('AS2D_SELECT_SPUE_ORDER_SU47',             	'SND_SELECT_SPUE_ORDER_SU47',            	'GAME_SFX', 85,         85),
		('AS2D_BIRTH_SPUE_ORDER_SU47',             		'SND_BIRTH_SPUE_ORDER_SU47',            	'GAME_SFX', 85,         85),
		('AS2D_SELECT_SPUE_NVOVRLORD',             		'SND_SELECT_SPUE_NVOVRLORD',            	'GAME_SFX', 85,         85),
		('AS2D_BIRTH_SPUE_NVOVRLORD',             		'SND_BIRTH_SPUE_NVOVRLORD',            		'GAME_SFX', 85,         85),
		('AS2D_SELECT_SPUE_FREEDOM_HELICARRIER',        'SND_SELECT_SPUE_FREEDOM_HELICARRIER',      'GAME_SFX', 85,         85),
		('AS2D_BIRTH_SPUE_FREEDOM_HELICARRIER',         'SND_BIRTH_SPUE_FREEDOM_HELICARRIER',       'GAME_SFX', 85,         85),
		('AS2D_SELECT_SPUE_AUTOCRACY_JUFORTRESSSHIP',   'SND_SELECT_SPUE_AUTOCRACY_JUFORTRESSSHIP', 'GAME_SFX', 85,         85),
		('AS2D_BIRTH_SPUE_AUTOCRACY_JUFORTRESSSHIP',    'SND_BIRTH_SPUE_AUTOCRACY_JUFORTRESSSHIP',  'GAME_SFX', 85,         85);

-- One prerecorded five-shot volley per firing model. Keep pitch fixed for the 190 ms spacing.
INSERT OR REPLACE INTO Audio_Sounds (SoundID, Filename, LoadType)
VALUES ('SND_SPUE_RIB_VOLLEY', 'SPUE_Rib_Volley', 'DynamicResident');

INSERT OR REPLACE INTO Audio_3DSounds (ScriptID, SoundID, SoundType, MinVolume, MaxVolume, PitchChangeDown, PitchChangeUp)
VALUES ('AS3D_SPUE_RIB_VOLLEY', 'SND_SPUE_RIB_VOLLEY', 'GAME_SFX', 90, 90, 0, 0);
