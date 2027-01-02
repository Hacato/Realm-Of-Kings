local s,id=GetID()
Duel.LoadScript("requipped.lua")
local R=Requipped
s.listed_series={R.SET}
function s.initial_effect(c)
 R.weapon(c)
 c:SetUniqueOnField(1,0,id,LOCATION_SZONE)
 R.equipstat(c,EFFECT_UPDATE_ATTACK,700);R.equipstat(c,EFFECT_UPDATE_DEFENSE,700)
 R.equipstat(c,EFFECT_ONLY_BE_ATTACKED,nil)
 local e=Effect.CreateEffect(c);e:SetType(EFFECT_TYPE_FIELD);e:SetCode(EFFECT_ONLY_ATTACK_MONSTER);e:SetRange(LOCATION_SZONE);e:SetTargetRange(0,LOCATION_MZONE);e:SetCondition(function(e) return c:GetEquipTarget()~=nil end);c:RegisterEffect(e)
end
