local s,id=GetID()
Duel.LoadScript("requipped.lua")
local R=Requipped
s.listed_series={R.SET}
function s.initial_effect(c)
 R.weapon(c)
 R.equipstat(c,EFFECT_UPDATE_ATTACK,750);R.equipstat(c,EFFECT_PIERCE,1)
 local e=Effect.CreateEffect(c);e:SetType(EFFECT_TYPE_FIELD);e:SetCode(EFFECT_CANNOT_ACTIVATE);e:SetRange(LOCATION_SZONE);e:SetProperty(EFFECT_FLAG_PLAYER_TARGET);e:SetTargetRange(0,1);e:SetValue(1);e:SetCondition(function(e) return c:GetEquipTarget()~=nil and Duel.GetAttacker()==c:GetEquipTarget() end);c:RegisterEffect(e)
end
