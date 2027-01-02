local s,id=GetID()
Duel.LoadScript("requipped.lua")
local R=Requipped
s.listed_series={R.SET}
function s.initial_effect(c)
 R.warriorequip(c)
 R.handproc(c,id,function(tp) return Duel.GetFieldGroupCount(tp,LOCATION_MZONE,0)==0 end)
 local e=Effect.CreateEffect(c);e:SetType(EFFECT_TYPE_SINGLE);e:SetCode(EFFECT_CANNOT_ATTACK);e:SetCondition(function(e) return not R.attached(c) end);c:RegisterEffect(e)
end
