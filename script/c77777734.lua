local s,id=GetID()
Duel.LoadScript("necromantic.lua")
local N=Necromantic
function s.initial_effect(c)
 N.whole(c)
 N.material(c,id,function(rc)
  N.single(rc,EFFECT_UPDATE_ATTACK,500);N.single(rc,EFFECT_UPDATE_DEFENSE,500)
  N.grant(rc,EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_F,EVENT_BATTLE_DAMAGE,nil,nil,function(e,tp) Duel.Damage(1-tp,500,REASON_EFFECT) end,function(e,tp,eg,ep) return ep==1-tp end,nil,nil,nil,CATEGORY_DAMAGE)
 end)
end
