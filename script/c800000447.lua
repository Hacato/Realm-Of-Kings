--Fancy HERO Shining Kosmos
local s,id=GetID()
function s.initial_effect(c)
 c:EnableReviveLimit()
 Synchro.AddProcedure(c,aux.FilterBoolFunction(Card.IsCode,800000441),1,1,Synchro.NonTuner(function(c) return c:IsCode(800000392) end),1,1)
 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetCategory(CATEGORY_NEGATE+CATEGORY_DESTROY)
 e:SetType(EFFECT_TYPE_QUICK_O)
 e:SetRange(LOCATION_MZONE)
 e:SetCode(EVENT_CHAINING)
 e:SetCondition(s.negcon)
 e:SetCost(Cost.Discard())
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
s.listed_names={800000441,800000392,800000391}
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
 Duel.Draw(tp,1,REASON_EFFECT)
end
function s.negcon(e,tp,eg,ep,ev,re,r,rp)
 if not Duel.IsChainNegatable(ev) or not re:IsHasProperty(EFFECT_FLAG_CARD_TARGET) then return false end
 local g=Duel.GetChainInfo(ev,CHAININFO_TARGET_CARDS)
 return g and g:IsExists(function(c) return c:IsOnField() and c:IsControler(tp) end,1,nil)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
 Duel.SetOperationInfo(0,CATEGORY_DESTROY,eg,1,0,0)
end
function s.filter(c,e,tp)
 return c:IsLevelBelow(4) and (c:IsSetCard(0x9008) or c:IsSetCard(0x1a02) or c:IsSetCard(0x1a03)) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.op(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler()
 if not Duel.NegateActivation(ev) then return end
 local tc=re:GetHandler()
 if not tc:IsRelateToEffect(re) or Duel.Destroy(tc,REASON_EFFECT)==0 then return end
 Duel.BreakEffect()
 if re:IsActiveType(TYPE_SPELL) then Duel.Recover(tp,math.max(0,c:GetAttack())//2,REASON_EFFECT)
 elseif re:IsActiveType(TYPE_TRAP) then Duel.Damage(1-tp,math.max(0,c:GetAttack())//2,REASON_EFFECT)
 elseif re:IsActiveType(TYPE_MONSTER) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
  local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.filter),tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
  if #g>0 then Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP) end
 end
end
