--Fancy HERO Kitami
local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetCategory(CATEGORY_DICE+CATEGORY_DESTROY)
 e:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
 e:SetCode(EVENT_BATTLE_START)
 e:SetCondition(function(e) return e:GetHandler():GetBattleTarget()~=nil end)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
end
function s.op(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler()
 local tc=c:GetBattleTarget()
 local n=Duel.TossDice(tp,1)
 if n>=2 and n<=5 and tc and tc:IsRelateToBattle() then
  if Duel.Destroy(tc,REASON_EFFECT)==0 then Duel.NegateAttack() end
 end
end
