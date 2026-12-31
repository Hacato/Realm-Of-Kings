local s,id=GetID()
Duel.LoadScript("requipped.lua")
local R=Requipped
s.listed_series={R.SET}
function s.initial_effect(c)
 R.weapon(c)
 R.equipstat(c,EFFECT_UPDATE_ATTACK,600);R.equipstat(c,EFFECT_UPDATE_DEFENSE,300)
 R.effect(c,EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O,EVENT_BATTLE_START,LOCATION_SZONE,2,nil,function(e,tp,eg,ep,ev,re,r,rp,chk)
  local tc=c:GetEquipTarget();local bc=tc and tc:GetBattleTarget();if chk==0 then return bc and bc:IsControler(1-tp) end
  Duel.SetOperationInfo(0,CATEGORY_DESTROY,bc,1,0,0)
 end,function(e,tp) local tc=c:GetEquipTarget();local bc=tc and tc:GetBattleTarget();if bc and bc:IsControler(1-tp) then Duel.Destroy(bc,REASON_EFFECT) end end,function(e) local tc=c:GetEquipTarget();return tc and tc:GetBattleTarget()~=nil end,nil,CATEGORY_DESTROY)
end
