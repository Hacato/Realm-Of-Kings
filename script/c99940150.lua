-- NGNL Take no Chances
local s,id=GetID()
s.listed_series={0x994}
s.roll_dice=true
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetCategory(CATEGORY_DICE|CATEGORY_TOHAND|CATEGORY_TOGRAVE)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetCode(EVENT_FREE_CHAIN)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
end
function s.filter(c)
 return c:IsFaceup() and c:IsSetCard(0x994) and c:IsAbleToHand()
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_MZONE,0,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_DICE,nil,0,tp,1)
end
function s.operation(e,tp)
 local d=Duel.TossDice(tp,1)
 local g=Duel.GetMatchingGroup(s.filter,tp,LOCATION_MZONE,0,nil)
 if #g==0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)
 local sg=g:Select(tp,1,math.min(d,#g),nil)
 if #sg==0 then return end
 Duel.SendtoHand(sg,nil,REASON_EFFECT)
 local n=sg:FilterCount(Card.IsLocation,nil,LOCATION_HAND)
 if n>0 then Duel.DiscardDeck(tp,math.min(n,Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)),REASON_EFFECT) end
end
