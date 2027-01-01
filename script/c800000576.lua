local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetCategory(CATEGORY_SPECIAL_SUMMON|CATEGORY_TOHAND|CATEGORY_SEARCH)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetCode(EVENT_FREE_CHAIN)
 e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
 e:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e:SetCost(s.cost)
 e:SetTarget(s.tg)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
end
s.listed_series={SET_DOGMATIKA,SET_DESPIA,SET_BYSTIAL,SET_SWORDSOUL,SET_BRANDED}
local sets={SET_DOGMATIKA,SET_DESPIA,SET_BYSTIAL,SET_SWORDSOUL}
function s.same(c,mc)
 for _,set in ipairs(sets) do if c:IsSetCard(set) and mc:IsSetCard(set) then return true end end
 return false
end
function s.spfilter(c,e,tp,mc)
 return c:IsMonster() and s.same(c,mc) and c:IsCanBeSpecialSummoned(e,0,tp,true,false)
end
function s.cfilter(c,e,tp)
 return c:IsMonster() and (not c:IsLocation(LOCATION_MZONE) or c:IsFaceup()) and c:IsSetCard(sets) and c:IsAbleToRemoveAsCost()
 and (Duel.GetLocationCount(tp,LOCATION_MZONE)>0 or c:IsLocation(LOCATION_MZONE) and c:GetSequence()<5)
 and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_GRAVE,0,1,c,e,tp,c)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_MZONE|LOCATION_GRAVE,0,1,nil,e,tp) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
 local g=Duel.SelectMatchingCard(tp,s.cfilter,tp,LOCATION_MZONE|LOCATION_GRAVE,0,1,1,nil,e,tp)
 local tc=g:GetFirst()
 e:SetLabelObject(tc)
 Duel.Remove(tc,POS_FACEUP,REASON_COST)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE) and s.spfilter(chkc,e,tp,e:GetLabelObject()) end
 if chk==0 then return true end
 local g=Duel.SelectTarget(tp,s.spfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp,e:GetLabelObject())
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,tp,LOCATION_GRAVE)
end
function s.search(c) return c:IsSpellTrap() and c:IsSetCard(SET_BRANDED) and not c:IsCode(id) and c:IsAbleToHand() end
function s.op(e,tp)
 local tc=Duel.GetFirstTarget()
 if not tc or not tc:IsRelateToEffect(e) or Duel.SpecialSummon(tc,0,tp,tp,true,false,POS_FACEUP)==0 then return end
 if Duel.IsExistingMatchingCard(s.search,tp,LOCATION_DECK|LOCATION_GRAVE,0,1,nil) and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then
  Duel.BreakEffect()
  local g=Duel.SelectMatchingCard(tp,s.search,tp,LOCATION_DECK|LOCATION_GRAVE,0,1,1,nil)
  if #g>0 then Duel.SendtoHand(g,nil,REASON_EFFECT) Duel.ConfirmCards(1-tp,g) end
 end
end
