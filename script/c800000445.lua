--Fancy HERO Ground Kosmos
local s,id=GetID()
function s.initial_effect(c)
 c:EnableReviveLimit()
 Synchro.AddProcedure(c,aux.FilterBoolFunction(Card.IsCode,800000439),1,1,Synchro.NonTuner(function(c) return c:IsCode(800000392) end),1,1)
 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetCategory(CATEGORY_DESTROY)
 e:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
 e:SetCode(EVENT_SPSUMMON_SUCCESS)
 e:SetCondition(function(e) return e:GetHandler():IsSummonType(SUMMON_TYPE_SYNCHRO) end)
 e:SetTarget(s.tg)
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
s.listed_names={800000439,800000392,800000391}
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
 if Duel.IsExistingMatchingCard(Card.IsAbleToHand,tp,0,LOCATION_ONFIELD,1,nil) then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)
  local g=Duel.SelectMatchingCard(tp,Card.IsAbleToHand,tp,0,LOCATION_ONFIELD,1,1,nil)
  Duel.SendtoHand(g,nil,REASON_EFFECT)
 end
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)>=3 end
end
function s.op(e,tp)
 if Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)<3 then return end
 local g=Duel.GetDecktopGroup(tp,3)
 Duel.ConfirmDecktop(tp,3)
 local n=g:FilterCount(function(c) return c:IsMonster() and (c:IsSetCard(0x9008) or c:IsSetCard(0x1a02) or c:IsSetCard(0x1a03)) end,nil)
 Duel.ShuffleDeck(tp)
 if n>0 and Duel.IsExistingMatchingCard(aux.TRUE,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil) then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
  local sg=Duel.SelectMatchingCard(tp,aux.TRUE,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,0,n,nil)
  Duel.Destroy(sg,REASON_EFFECT)
 end
end
