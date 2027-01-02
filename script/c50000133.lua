--Dragon Slayer - Wendy
local s,id=GetID()
function s.initial_effect(c)
 c:EnableReviveLimit()
 Link.AddProcedure(c,function(c) return not c:IsType(TYPE_TOKEN) end,2,2,function(g) return g:GetClassCount(Card.GetRace)==1 end)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_FIELD)
 e:SetCode(EFFECT_CHANGE_DAMAGE)
 e:SetRange(LOCATION_MZONE)
 e:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
 e:SetTargetRange(1,0)
 e:SetValue(function(e,re,val) return val//2 end)
 c:RegisterEffect(e)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_IGNITION)
 e1:SetRange(LOCATION_MZONE)
 e1:SetCountLimit(1)
 e1:SetTarget(s.lvtg)
 e1:SetOperation(s.lvop)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetCategory(CATEGORY_RECOVER)
 e2:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O)
 e2:SetCode(EVENT_ATTACK_ANNOUNCE)
 e2:SetRange(LOCATION_MZONE)
 e2:SetCountLimit(1,id)
 e2:SetCondition(function(e) return Duel.GetAttackTarget()==e:GetHandler() end)
 e2:SetTarget(s.negtg)
 e2:SetOperation(s.negop)
 c:RegisterEffect(e2)
end
function s.lvfilter(c) return c:IsFaceup() and c:HasLevel() and not c:IsLevel(2) end
function s.lvtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return e:GetHandler():GetLinkedGroup():IsExists(s.lvfilter,1,nil) end
end
function s.lvop(e,tp)
 local c=e:GetHandler()
 if not c:IsRelateToEffect(e) then return end
 for tc in c:GetLinkedGroup():Filter(s.lvfilter,nil):Iter() do
  local e1=Effect.CreateEffect(c)
  e1:SetType(EFFECT_TYPE_SINGLE)
  e1:SetCode(EFFECT_CHANGE_LEVEL)
  e1:SetValue(2)
  e1:SetReset(RESET_EVENT|RESETS_STANDARD)
  tc:RegisterEffect(e1)
 end
end
function s.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 Duel.SetOperationInfo(0,CATEGORY_RECOVER,nil,0,tp,math.max(Duel.GetAttacker():GetAttack(),0)//2)
end
function s.negop(e,tp)
 local ac=Duel.GetAttacker()
 if ac and Duel.NegateAttack() then Duel.Recover(tp,math.max(ac:GetAttack(),0)//2,REASON_EFFECT) end
end
