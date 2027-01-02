--!strict
-- Uploaded asset ids. Source files live in assets/. Upload to the Group, never to a personal account.

-- Printed by tools/blender/export_asset.py. `offset` = pivot to mesh center.
export type MeshAsset = { id: string, size: Vector3, offset: Vector3 }

local Assets = {}

-- Written by tools/read-import.mjs. Uploaded by Dhanes for testing: import again and replace once the Group exists.
Assets.meshes = {
	Item_DollBrave = { id = "rbxassetid://131870735128810", size = Vector3.new(1.921, 2.744, 1.429), offset = Vector3.new(0.012, 0.436, -0.027) },
	Item_DollBunny = { id = "rbxassetid://82673721442287", size = Vector3.new(1.584, 2.989, 1.605), offset = Vector3.new(0.01, 0.558, -0.017) },
	Item_DollCool = { id = "rbxassetid://108502923882381", size = Vector3.new(1.657, 2.811, 1.435), offset = Vector3.new(-0.067, 0.475, -0.024) },
	Item_DollGrumpy = { id = "rbxassetid://108980720654492", size = Vector3.new(1.601, 2.82, 1.565), offset = Vector3.new(0, 0.483, -0.088) },
	Item_DollLaugh = { id = "rbxassetid://123666895732366", size = Vector3.new(1.972, 2.745, 1.448), offset = Vector3.new(0.001, 0.444, -0.039) },
	Item_DollSleepy = { id = "rbxassetid://120267338228133", size = Vector3.new(1.817, 2.806, 1.463), offset = Vector3.new(-0.118, 0.49, -0.016) },
	Lobby_Ambulance = { id = "rbxassetid://122213113805982", size = Vector3.new(8.8, 8.99, 16.46), offset = Vector3.new(0, 4.595, 0.03) },
	Lobby_Ambulance_Interior = { id = "rbxassetid://99090212613135", size = Vector3.new(6.7, 6.2, 9.24), offset = Vector3.new(0, 4.48, 2.49) },
	Lobby_Ambulance_DoorL = { id = "rbxassetid://137575980804167", size = Vector3.new(3.32, 6.02, 0.895), offset = Vector3.new(-1.69, 4.51, 7.273) },
	Lobby_Ambulance_DoorR = { id = "rbxassetid://122795617442408", size = Vector3.new(3.32, 6.02, 0.895), offset = Vector3.new(1.69, 4.51, 7.273) },
	Lobby_Ambulance_Wheel = { id = "rbxassetid://124463048744874", size = Vector3.new(0.97, 2.6, 2.6), offset = Vector3.new(-3.645, 1.3, -5.45) },
	Lobby_Ambulance_LightA = { id = "rbxassetid://112647324476046", size = Vector3.new(1.9, 0.75, 1.04), offset = Vector3.new(1.6, 8.795, -1.5) },
	Lobby_Ambulance_LightB = { id = "rbxassetid://107322897612578", size = Vector3.new(1.9, 0.75, 1.04), offset = Vector3.new(-1.6, 8.795, -1.5) },
	Lobby_AmbulanceSmall = { id = "rbxassetid://76960658821651", size = Vector3.new(8.59, 9.17, 16.46), offset = Vector3.new(0, 4.585, 0.03) },
	Lobby_Bassinet = { id = "rbxassetid://117486001555267", size = Vector3.new(2.7, 2.12, 2.612), offset = Vector3.new(0, 1.06, -0.012) },
	Lobby_Bassinet_Cabinet = { id = "rbxassetid://114452448275106", size = Vector3.new(2.1, 0.86, 1.97), offset = Vector3.new(0, 0.81, 0.015) },
	Lobby_BounceBed = { id = "rbxassetid://74430631808116", size = Vector3.new(7.199, 4.38, 10.68), offset = Vector3.new(0, 2.19, 0) },
	Lobby_BounceBed_Mattress = { id = "rbxassetid://131655008704325", size = Vector3.new(6.663, 2.517, 9.221), offset = Vector3.new(0, 1.543, 0.01) },
	Lobby_BounceBed_Cloth = { id = "rbxassetid://87713129894857", size = Vector3.new(6.945, 1.159, 6.31), offset = Vector3.new(-0.012, 1.45, -1.525) },
	Lobby_Entrance = { id = "rbxassetid://71894599957713", size = Vector3.new(54.04, 5.95, 8.63), offset = Vector3.new(0, 2.975, 2.875) },
	Lobby_Entrance_Canopy = { id = "rbxassetid://100885386545489", size = Vector3.new(54.2, 6.7, 11.3), offset = Vector3.new(0, 3.43, 1.55) },
	Lobby_Entrance_Lobby = { id = "rbxassetid://99715626129294", size = Vector3.new(31.18, 6.06, 10.222), offset = Vector3.new(-0.39, 3.03, 8.919) },
	Lobby_HeartMascot = { id = "rbxassetid://117738847605292", size = Vector3.new(4.722, 4.579, 2.737), offset = Vector3.new(0.342, 2.29, -0.124) },
	Lobby_Helicopter = { id = "rbxassetid://90250594658847", size = Vector3.new(5.93, 8.135, 14.25), offset = Vector3.new(0, 4.093, 2.775) },
	Lobby_Helicopter_Rotor = { id = "rbxassetid://70422805905759", size = Vector3.new(12.909, 0.96, 12.277), offset = Vector3.new(0, 7.74, -0.512) },
	Lobby_Helicopter_TailRotor = { id = "rbxassetid://113242707661597", size = Vector3.new(0.42, 1.88, 1.928), offset = Vector3.new(-0.01, 5.36, 8.35) },
	Lobby_Teddy = { id = "rbxassetid://126677982444391", size = Vector3.new(2.418, 2.969, 2.091), offset = Vector3.new(0, 1.494, -0.074) },
	Lobby_Teddy_Details = { id = "rbxassetid://124908457913257", size = Vector3.new(1.853, 2.621, 1.122), offset = Vector3.new(0, 1.533, -0.583) },
	Lobby_Tower = { id = "rbxassetid://101749559969641", size = Vector3.new(37.44, 39.711, 23.082), offset = Vector3.new(0, 19.906, 7.459) },
	Lobby_Tower_Lift = { id = "rbxassetid://99912583899731", size = Vector3.new(5.231, 5.1, 2.852), offset = Vector3.new(-11.95, 16.15, -1.886) },
	Lobby_WardBed = { id = "rbxassetid://100270289923824", size = Vector3.new(5.277, 4.097, 7.64), offset = Vector3.new(0, 2.048, 0) },
	Lobby_WardBed_Cloth = { id = "rbxassetid://103896582654410", size = Vector3.new(4.681, 2.61, 7.06), offset = Vector3.new(0.002, 2.255, -0.11) },
	Lobby_Wheelchair = { id = "rbxassetid://122155940142288", size = Vector3.new(3.69, 4.41, 4.65), offset = Vector3.new(0, 2.205, -0.165) },
	Lobby_Wheelchair_Pads = { id = "rbxassetid://111314080827603", size = Vector3.new(2.96, 2.518, 2.395), offset = Vector3.new(0, 2.739, 0.198) },
	Wear_DoctorSuit = { id = "rbxassetid://73686479740691", size = Vector3.new(2.32, 2.005, 1.542), offset = Vector3.new(0, 0.002, 0.001) },
	Wear_DoctorSuit_Details = { id = "rbxassetid://104089780086945", size = Vector3.new(1.64, 1.694, 1.473), offset = Vector3.new(0.005, 0.217, -0.048) },
	Wear_DoctorSuit_Waist = { id = "rbxassetid://131462748391364", size = Vector3.new(2.2, 0.56, 1.25), offset = Vector3.new(0, -1.05, 0) },
	Wear_DoctorSuit_Bow = { id = "rbxassetid://119746053772090", size = Vector3.new(0.65, 0.5, 0.122), offset = Vector3.new(-0.001, -1.164, -0.7) },
	Wear_DoctorSuit_Sleeve = { id = "rbxassetid://98369459128803", size = Vector3.new(1.25, 1.435, 1.27), offset = Vector3.new(-1.5, 0.221, 0) },
	Wear_DoctorSuit_Thigh = { id = "rbxassetid://114096107132552", size = Vector3.new(1.15, 1.37, 1.27), offset = Vector3.new(-0.5, -1.515, 0) },
	Wear_DoctorSuit_Shin = { id = "rbxassetid://132466668787082", size = Vector3.new(1.18, 1.27, 1.36), offset = Vector3.new(-0.5, -2.155, 0) },
	Wear_DoctorSuit_Shoe = { id = "rbxassetid://108953287854407", size = Vector3.new(1.18, 0.27, 1.37), offset = Vector3.new(-0.5, -2.675, -0.11) },
	Wear_DoctorSuit_Toe = { id = "rbxassetid://89540108755486", size = Vector3.new(1.24, 0.27, 1.43), offset = Vector3.new(-0.5, -2.79, -0.11) },
	Wear_HeadMirror = { id = "rbxassetid://122889286695674", size = Vector3.new(1.564, 0.57, 1.59), offset = Vector3.new(0, 0.155, 0.005) },
	Wear_HeadMirror_Details = { id = "rbxassetid://134473751423068", size = Vector3.new(1.633, 0.931, 2.019), offset = Vector3.new(0, 0.135, -0.185) },
	Wear_HeadMirror_Stripe = { id = "rbxassetid://89753224150181", size = Vector3.new(0.367, 0.358, 1.522), offset = Vector3.new(0, 0.293, 0.008) },
	Wear_HeadMirror_Dots = { id = "rbxassetid://81861766277226", size = Vector3.new(1.205, 0.209, 1.071), offset = Vector3.new(0, 0.339, -0.11) },
	Wear_HeadMirror_Ring = { id = "rbxassetid://139838179853572", size = Vector3.new(0.948, 0.133, 0.948), offset = Vector3.new(0, 0.389, 0.02) },
	Wear_ScrubCap = { id = "rbxassetid://83565426962269", size = Vector3.new(1.75, 1.257, 1.832), offset = Vector3.new(0, -0.088, 0.087) },
	Wear_ScrubCap_Stripe = { id = "rbxassetid://98835927880046", size = Vector3.new(0.407, 0.403, 1.75), offset = Vector3.new(0, 0.359, 0.042) },
	Wear_ScrubCap_Dots = { id = "rbxassetid://71827533472555", size = Vector3.new(1.288, 0.179, 1.154), offset = Vector3.new(0, 0.429, -0.082) },
	Wear_ScrubCap_Ring = { id = "rbxassetid://139845225860804", size = Vector3.new(1.05, 0.109, 1.05), offset = Vector3.new(0, 0.467, 0.07) },
	Wear_TallCap = { id = "rbxassetid://100294361902370", size = Vector3.new(2.03, 1.76, 1.979), offset = Vector3.new(0, 0.56, 0.04) },
	Wear_TallCap_Details = { id = "rbxassetid://104259178302357", size = Vector3.new(0.26, 0.232, 0.085), offset = Vector3.new(0, -0.172, -0.823) },
	Wear_TallCap_Stripe = { id = "rbxassetid://131886870786236", size = Vector3.new(0.448, 0.35, 1.819), offset = Vector3.new(0, 1.295, 0.04) },
	Wear_TallCap_Dots = { id = "rbxassetid://116281351108623", size = Vector3.new(1.395, 0.195, 1.248), offset = Vector3.new(0, 1.341, -0.104) },
	Wear_TallCap_Ring = { id = "rbxassetid://88549288623653", size = Vector3.new(1.2, 0.132, 1.2), offset = Vector3.new(0, 1.371, 0.05) },
} :: { [string]: MeshAsset } -- key: machine id, or Item_/Prop_/Patient_ name
Assets.images = {} :: { [string]: string }
Assets.sounds = {} :: { [string]: string }
Assets.animations = {} :: { [string]: string }

-- Place ids per experience, looked up with game.GameId. One row for the public game, one per test experience.
Assets.places = {} :: { [number]: { Lobby: number, Hospital: number } }

return Assets
