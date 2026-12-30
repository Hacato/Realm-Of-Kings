--Fairy Spirit - Scorpio
local s,id=GetID()
function s.initial_effect(c)
 c:EnableReviveLimit()
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetCode(EFFECT_ATTACK_ALL)
 e1:SetValue(1)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
 e2:SetCode(EFFECT_DESTROY_REPLACE)
 e2:SetRange(LOCATION_MZONE)
 e2:SetTarget(s.reptg)
 e2:SetValue(s.repval)
 e2:SetOperation(s.repop)
 c:RegisterEffect(e2)
end
s.listed_names={50000093}
function s.protected(c,tp)
 return c:IsFaceup() and c:IsControler(tp) and c:IsLocation(LOCATION_MZONE) and c:IsType(TYPE_RITUAL) and c:IsMonster()
  and c:IsReason(REASON_EFFECT) and not c:IsReason(REASON_REPLACE)
end
function s.fodder(c)
 return c:IsMonster() and (c:IsType(TYPE_RITUAL) or (c:IsAttribute(ATTRIBUTE_LIGHT) and c:IsAttack(1850))) and c:IsAbleToRemove()
end
function s.reptg(e,tp,eg,ep,ev,re,r,rp,chk)
 local n=eg:FilterCount(s.protected,nil,tp)
 if chk==0 then return n>0 and Duel.IsExistingMatchingCard(s.fodder,tp,LOCATION_GRAVE,0,n,nil) end
 if not Duel.SelectEffectYesNo(tp,e:GetHandler(),96) then return false end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
 local g=Duel.SelectMatchingCard(tp,s.fodder,tp,LOCATION_GRAVE,0,n,n,nil)
 if #g~=n then return false end
 g:KeepAlive()
 e:SetLabelObject(g)
 return true
end
function s.repval(e,c)
 return s.protected(c,e:GetHandlerPlayer())
end
function s.repop(e,tp,eg,ep,ev,re,r,rp)
 local g=e:GetLabelObject()
 if g then Duel.Remove(g,POS_FACEUP,REASON_EFFECT) g:DeleteGroup() end
end
