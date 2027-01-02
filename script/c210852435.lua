--Red-Eyes Gamble
local s,id=GetID()
local SET=0x3b
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetCode(EVENT_FREE_CHAIN)
 e:SetCategory(CATEGORY_DICE|CATEGORY_DRAW|CATEGORY_HANDES)
 e:SetCost(s.cost)
 e:SetTarget(s.tg)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
end
s.listed_series={SET}
s.roll_dice=true
function s.costfilter(c,tp)
 local ht=Duel.GetFieldGroupCount(tp,LOCATION_HAND,0)-(c:IsLocation(LOCATION_HAND) and 1 or 0)
 return c:IsSetCard(SET) and (c:IsLocation(LOCATION_HAND) or c:IsFaceup()) and c:IsAbleToGraveAsCost() and ht<5 and Duel.IsPlayerCanDraw(tp,5-ht)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_HAND|LOCATION_ONFIELD,0,1,e:GetHandler(),tp) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
 Duel.SendtoGrave(Duel.SelectMatchingCard(tp,s.costfilter,tp,LOCATION_HAND|LOCATION_ONFIELD,0,1,1,e:GetHandler(),tp),REASON_COST)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 local ct=Duel.GetMatchingGroupCount(aux.FaceupFilter(Card.IsSetCard,SET),tp,LOCATION_ONFIELD,0,nil)
 Duel.SetOperationInfo(0,CATEGORY_DICE,nil,0,tp,ct)
 Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,math.max(0,5-Duel.GetFieldGroupCount(tp,LOCATION_HAND,0)))
 Duel.SetPossibleOperationInfo(0,CATEGORY_HANDES,nil,0,tp,1)
end
function s.op(e,tp)
 local ct=Duel.GetMatchingGroupCount(aux.FaceupFilter(Card.IsSetCard,SET),tp,LOCATION_ONFIELD,0,nil)
 -- No lowest result exists if all Red-Eyes cards leave before resolution.
 if ct==0 then return end
 local results={Duel.TossDice(tp,ct)}
 if #results==0 then return end
 local ht=Duel.GetFieldGroupCount(tp,LOCATION_HAND,0)
 if ht>=5 or Duel.Draw(tp,5-ht,REASON_EFFECT)==0 then return end
 local n=math.min(math.min(table.unpack(results))-1,Duel.GetFieldGroupCount(tp,LOCATION_HAND,0))
 if n>0 then Duel.BreakEffect();Duel.DiscardHand(tp,aux.TRUE,n,n,REASON_EFFECT|REASON_DISCARD) end
end
