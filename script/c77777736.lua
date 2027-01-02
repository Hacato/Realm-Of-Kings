local s,id=GetID()
Duel.LoadScript("necromantic.lua")
local N=Necromantic
function s.initial_effect(c)
 N.effect(c,EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O,EVENT_REMOVE,nil,nil,nil,function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsPlayerCanDraw(tp,1) end end,function(e,tp) Duel.Draw(tp,1,REASON_EFFECT) end,nil,nil,CATEGORY_DRAW,EFFECT_FLAG_DELAY)
 N.material(c,id,function(rc)
  N.grant(rc,EFFECT_TYPE_SINGLE|EFFECT_TYPE_CONTINUOUS,EVENT_PRE_DAMAGE_CALCULATE,nil,nil,function(e,tp)
   local a=e:GetHandler();local d=Duel.GetAttackTarget();if Duel.GetAttacker()==a and d and d:IsFaceup() and d:HasLevel() and d:GetLevel()<=a:GetOriginalLevel() then
    local es=N.single(d,EFFECT_SET_ATTACK_FINAL,0);es:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_DAMAGE)
   end
  end)
 end)
end
