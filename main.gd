extends Node3D
const PlayerScript=preload("res://player.gd")
const EnemyScript=preload("res://enemy.gd")
func _ready():
 var env=WorldEnvironment.new(); var e=Environment.new(); e.background_mode=Environment.BG_COLOR; e.background_color=Color("#06121d"); e.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color=Color("#39718c"); e.ambient_light_energy=0.35; e.fog_enabled=true; e.fog_light_color=Color("#16394a"); e.fog_density=0.018; env.environment=e; add_child(env)
 _box(Vector3(0,-.5,-12),Vector3(28,1,50),Color("#101c25")); _box(Vector3(-14,3,-12),Vector3(1,7,50),Color("#182c38")); _box(Vector3(14,3,-12),Vector3(1,7,50),Color("#182c38"))
 for z in [-8,-22,-36]: _box(Vector3(0,1.2,z),Vector3(5,2.4,.6),Color("#253c46"))
 for z in [-5,-18,-31]: var l=OmniLight3D.new(); l.position=Vector3(0,5,z); l.light_color=Color("#ff7040"); l.light_energy=5; l.omni_range=12; add_child(l)
 var p=CharacterBody3D.new(); p.set_script(PlayerScript); p.position=Vector3(0,1.2,8); add_child(p)
 for pos in [Vector3(-8,1,-10),Vector3(8,1,-18),Vector3(0,1,-30)]: var n=CharacterBody3D.new(); n.set_script(EnemyScript); n.position=pos; n.target=p; add_child(n)
 var rain=GPUParticles3D.new(); rain.amount=900; rain.lifetime=1.6; rain.position=Vector3(0,10,-12); var pm=ParticleProcessMaterial.new(); pm.direction=Vector3(0,-1,0); pm.initial_velocity_min=18; pm.initial_velocity_max=25; pm.gravity=Vector3(0,-5,0); rain.process_material=pm; var mesh=BoxMesh.new(); mesh.size=Vector3(.015,.35,.015); rain.draw_pass_1=mesh; add_child(rain)
func _box(pos,size,color):
 var b=StaticBody3D.new(); b.position=pos; var c=CollisionShape3D.new(); var s=BoxShape3D.new(); s.size=size; c.shape=s; b.add_child(c); var m=MeshInstance3D.new(); var bm=BoxMesh.new(); bm.size=size; var mat=StandardMaterial3D.new(); mat.albedo_color=color; bm.material=mat; m.mesh=bm; b.add_child(m); add_child(b)
