--!strict
-- Uploaded asset ids. Source files live in assets/. Upload to the Group, never to a personal account.

-- Printed by tools/blender/export_asset.py. `offset` = pivot to mesh center.
export type MeshAsset = { id: string, size: Vector3, offset: Vector3 }

local Assets = {}

Assets.meshes = {} :: { [string]: MeshAsset } -- key: machine id, or Item_/Prop_/Patient_ name
Assets.images = {} :: { [string]: string }
Assets.sounds = {} :: { [string]: string }
Assets.animations = {} :: { [string]: string }

-- Place ids per experience, looked up with game.GameId. One row for the public game, one per test experience.
Assets.places = {} :: { [number]: { Lobby: number, Hospital: number } }

return Assets
