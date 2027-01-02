--Fancy HERO Shadow Kosmos
local s,id=GetID()
function s.initial_effect(c)
 c:EnableReviveLimit()
 Synchro.AddProcedure(c,aux.FilterBoolFunction(Card.IsCode,800000438),1,1,Synchro.NonTuner(function(c) return c:IsCode(800000392) end),1,1)
 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetCategory(CATEGORY_DESTROY+CATEGORY_DAMAGE)
 e:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
 e:SetCode(EVENT_PRE_DAMAGE_CALCULATE)
 e:SetCondition(s.con)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
 local ep=Effect.CreateEffect(c)
 ep:SetDescription(aux.Stringid(id,1))
 ep:SetCategory(CATEGORY_TODECK+CATEGORY_TOHAND)
 ep:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
 ep:SetCode(EVENT_PHASE|PHASE_END)
 ep:SetRange(LOCATION_MZONE)
 ep:SetCountLimit(1)
 ep:SetOperation(s.endop)
 c:RegisterEffect(ep)
end
s.listed_names={800000438,800000392,800000391}
s.listed_series={0x9008,0x1a01}
function s.endop(e,tp)
 local c=e:GetHandler()
 if not c:IsRelateToEffect(e) or Duel.SendtoDeck(c,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)==0 or not c:IsLocation(LOCATION_EXTRA) then return end
 local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(function(tc) return tc:IsCode(800000391) and tc:IsAbleToHand() end),tp,LOCATION_GRAVE,0,nil)
 if #g==0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local sg=g:Select(tp,1,1,nil)
 if Duel.SendtoHand(sg,nil,REASON_EFFECT)==0 then return end
 Duel.ConfirmCards(1-tp,sg)
 Duel.BreakEffect()
 if Duel.IsExistingMatchingCard(Card.IsAbleToRemove,tp,LOCATION_ONFIELD|LOCATION_GRAVE,LOCATION_ONFIELD|LOCATION_GRAVE,1,nil) then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
  local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(Card.IsAbleToRemove),tp,LOCATION_ONFIELD|LOCATION_GRAVE,LOCATION_ONFIELD|LOCATION_GRAVE,1,1,nil)
  Duel.Remove(g,POS_FACEUP,REASON_EFFECT)
 end
end
function s.con(e,tp)
 local tc=e:GetHandler():GetBattleTarget()
 return tc and tc:IsFaceup() and not tc:IsAttribute(ATTRIBUTE_DARK)
end
function s.op(e,tp)
 local tc=e:GetHandler():GetBattleTarget()
 if not tc or not tc:IsRelateToBattle() or not tc:IsFaceup() then return end
 local atk=math.max(0,tc:GetAttack())
 if Duel.Destroy(tc,REASON_EFFECT)>0 then Duel.Damage(1-tp,atk,REASON_EFFECT) else Duel.NegateAttack() end
end
