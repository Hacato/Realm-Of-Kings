--Fancy HERO Sky Kosmos
local s,id=GetID()
function s.initial_effect(c)
 c:EnableReviveLimit()
 Synchro.AddProcedure(c,aux.FilterBoolFunction(Card.IsCode,800000440),1,1,Synchro.NonTuner(function(c) return c:IsCode(800000392) end),1,1)
 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetCategory(CATEGORY_POSITION+CATEGORY_DESTROY)
 e:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
 e:SetCode(EVENT_SPSUMMON_SUCCESS)
 e:SetCondition(function(e) return e:GetHandler():IsSummonType(SUMMON_TYPE_SYNCHRO) end)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_SINGLE)
 e2:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
 e2:SetCondition(function(e) local p=e:GetHandlerPlayer() return Duel.GetLP(p)<Duel.GetLP(1-p) end)
 e2:SetValue(1)
 c:RegisterEffect(e2)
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
s.listed_names={800000440,800000392,800000391}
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
 Duel.DiscardDeck(1-tp,1,REASON_EFFECT)
end
function s.op(e,tp)
 local g=Duel.GetMatchingGroup(function(c) return c:IsCanChangePosition() and not c:IsType(TYPE_LINK) end,tp,0,LOCATION_MZONE,nil)
 if #g==0 or Duel.ChangePosition(g,POS_FACEUP_DEFENSE,POS_FACEUP_DEFENSE,POS_FACEUP_ATTACK,POS_FACEUP_ATTACK,true)==0 then return end
 local changed=Duel.GetOperatedGroup()
 local ct=changed:FilterCount(Card.IsType,nil,TYPE_FLIP)
 if ct>0 and Duel.IsExistingMatchingCard(aux.TRUE,tp,0,LOCATION_SZONE|LOCATION_FZONE,1,nil) then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
  local sg=Duel.SelectMatchingCard(tp,aux.TRUE,tp,0,LOCATION_SZONE|LOCATION_FZONE,0,ct,nil)
  Duel.Destroy(sg,REASON_EFFECT)
 end
end
