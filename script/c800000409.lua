--Fancy HERO Mynia
local s,id=GetID()
function s.initial_effect(c)
 c:EnableReviveLimit()
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_SINGLE)
 e:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
 e:SetCode(EFFECT_SPSUMMON_CONDITION)
 e:SetValue(aux.FALSE)
 c:RegisterEffect(e)
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_SINGLE)
 e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE+EFFECT_FLAG_CANNOT_DISABLE)
 e2:SetRange(LOCATION_MZONE|LOCATION_GRAVE)
 e2:SetCode(EFFECT_ADD_CODE)
 e2:SetValue(800000389)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetType(EFFECT_TYPE_SINGLE)
 e3:SetCode(EFFECT_PIERCE)
 c:RegisterEffect(e3)
 local e4=Effect.CreateEffect(c)
 e4:SetDescription(aux.Stringid(id,0))
 e4:SetCategory(CATEGORY_DESTROY)
 e4:SetType(EFFECT_TYPE_IGNITION)
 e4:SetRange(LOCATION_MZONE)
 e4:SetCountLimit(1)
 e4:SetCost(s.cost)
 e4:SetTarget(s.tg)
 e4:SetOperation(s.op)
 c:RegisterEffect(e4)
end
s.listed_names={800000389,800000410}
s.aurelius_base=800000389
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 local c=e:GetHandler()
 if chk==0 then return c:GetAttackAnnouncedCount()==0 and Duel.IsExistingMatchingCard(Card.IsDiscardable,tp,LOCATION_HAND,0,1,nil) end
 Duel.DiscardHand(tp,Card.IsDiscardable,1,1,REASON_COST|REASON_DISCARD)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
 e1:SetCode(EFFECT_CANNOT_ATTACK)
 e1:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END)
 c:RegisterEffect(e1)
end
function s.filter(c)
 return c:IsFaceup() and c:GetBaseAttack()>=0
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(function(c,atk) return s.filter(c) and c:GetBaseAttack()<atk end,tp,0,LOCATION_MZONE,1,nil,e:GetHandler():GetAttack()) end
 Duel.SetOperationInfo(0,CATEGORY_DESTROY,nil,1,1-tp,LOCATION_MZONE)
end
function s.op(e,tp)
 local c=e:GetHandler()
 if not c:IsFaceup() or not c:IsRelateToEffect(e) then return end
 local g=Duel.GetMatchingGroup(s.filter,tp,0,LOCATION_MZONE,nil)
 if #g==0 then return end
 local tg,val=g:GetMinGroup(Card.GetBaseAttack)
 if val>=c:GetAttack() then return end
 if #tg>1 then Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY);tg=tg:Select(tp,1,1,nil) end
 Duel.Destroy(tg,REASON_EFFECT)
end
