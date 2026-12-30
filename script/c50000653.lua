--Whitewing Catria
local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetCategory(CATEGORY_DRAW|CATEGORY_TODECK)
 e:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_F)
 e:SetCode(EVENT_BE_MATERIAL)
 e:SetCountLimit(1,id)
 e:SetCondition(s.condition)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
end
function s.condition(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler()
 local rc=c:GetReasonCard()
 return c:IsLocation(LOCATION_GRAVE) and (r&REASON_SYNCHRO)~=0 and rc and rc:IsRace(RACE_WARRIOR)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
function s.operation(e,tp)
 if Duel.Draw(tp,1,REASON_EFFECT)>0 then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
  local g=Duel.SelectMatchingCard(tp,Card.IsAbleToDeck,tp,LOCATION_HAND,0,1,1,nil)
  if #g>0 then Duel.SendtoDeck(g,nil,SEQ_DECKBOTTOM,REASON_EFFECT) end
 end
end
