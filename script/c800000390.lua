--Fancy HERO Hanna
local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetCategory(CATEGORY_DESTROY)
 e:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
 e:SetCode(EVENT_BATTLE_START)
 e:SetCondition(s.con)
 e:SetTarget(s.tg)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
end
function s.con(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler()
 local tc=c:GetBattleTarget()
 return c==Duel.GetAttacker() and tc and tc:IsFaceup() and tc:IsDefensePos()
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 Duel.SetOperationInfo(0,CATEGORY_DESTROY,e:GetHandler():GetBattleTarget(),1,0,0)
end
function s.op(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler()
 local tc=c:GetBattleTarget()
 if tc and tc:IsRelateToBattle() and tc:IsFaceup() and tc:IsDefensePos() then Duel.Destroy(tc,REASON_EFFECT) end
end
