local s,id=GetID()
Duel.LoadScript("requipped.lua")
local R=Requipped
s.listed_series={R.SET}
function s.initial_effect(c)
 R.weapon(c)
 R.equipstat(c,EFFECT_UPDATE_ATTACK,1000);R.equipstat(c,EFFECT_UPDATE_DEFENSE,-1000);R.equipstat(c,EFFECT_CANNOT_DIRECT_ATTACK,1)
 R.effect(c,EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS,EVENT_DAMAGE_CALCULATED,LOCATION_SZONE,nil,nil,nil,function(e,tp)
  local m=c:GetEquipTarget();local tc=Duel.GetAttackTarget()
  if m and Duel.GetAttacker()==m and tc and tc:IsFaceup() and tc:IsDefensePos() then
   local es=Effect.CreateEffect(c);es:SetType(EFFECT_TYPE_SINGLE);es:SetCode(EFFECT_UPDATE_DEFENSE);es:SetValue(-500);es:SetReset(RESET_EVENT|RESETS_STANDARD);tc:RegisterEffect(es)
  end
 end)
end
