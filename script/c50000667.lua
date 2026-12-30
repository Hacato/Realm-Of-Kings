--Purrloin - Yell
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
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
 e1:SetCode(EFFECT_DESTROY_REPLACE)
 e1:SetRange(LOCATION_GRAVE)
 e1:SetTarget(s.reptg)
 e1:SetValue(function(e,c) return c==e:GetLabelObject() end)
 e1:SetOperation(s.repop)
 c:RegisterEffect(e1)
end
function s.condition(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler()
 local rc=c:GetReasonCard()
 return c:IsLocation(LOCATION_GRAVE) and (r&REASON_LINK)~=0 and rc and rc:IsAttribute(ATTRIBUTE_DARK)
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
function s.repfilter(c)
 return c:IsFaceup() and c:IsAttribute(ATTRIBUTE_DARK) and c:IsLocation(LOCATION_EMZONE) and c:IsReason(REASON_BATTLE) and not c:IsReason(REASON_REPLACE)
end
function s.reptg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return e:GetHandler():IsAbleToRemove() and eg:IsExists(s.repfilter,1,nil) end
 if not Duel.SelectEffectYesNo(tp,e:GetHandler(),96) then return false end
 local g=eg:Filter(s.repfilter,nil)
 local tc=g:GetFirst()
 if #g>1 then Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESREPLACE);tc=g:Select(tp,1,1,nil):GetFirst() end
 e:SetLabelObject(tc)
 return true
end
function s.repop(e,tp)
 Duel.Remove(e:GetHandler(),POS_FACEUP,REASON_EFFECT|REASON_REPLACE)
end
