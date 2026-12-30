--Archanean Pegasus Knight Caeda
local s,id=GetID()
function s.initial_effect(c)
 c:EnableReviveLimit()
 Synchro.AddProcedure(c,nil,1,1,Synchro.NonTuner(nil),1,99)
 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
 e:SetCode(EVENT_SPSUMMON_SUCCESS)
 e:SetProperty(EFFECT_FLAG_DELAY|EFFECT_FLAG_CARD_TARGET)
 e:SetCountLimit(1,id)
 e:SetCondition(function(e) return e:GetHandler():IsSummonType(SUMMON_TYPE_SYNCHRO) end)
 e:SetTarget(s.sptg)
 e:SetOperation(s.spop)
 c:RegisterEffect(e)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,1))
 e2:SetCategory(CATEGORY_NEGATE|CATEGORY_SPECIAL_SUMMON)
 e2:SetType(EFFECT_TYPE_QUICK_O)
 e2:SetCode(EVENT_CHAINING)
 e2:SetRange(LOCATION_MZONE)
 e2:SetCountLimit(1,{id,1})
 e2:SetCondition(s.negcon)
 e2:SetTarget(s.negtg)
 e2:SetOperation(s.negop)
 c:RegisterEffect(e2)
end
function s.spfilter(c,e,tp)
 return c:IsLevel(1) and c:IsRace(RACE_WARRIOR) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE) and s.spfilter(chkc,e,tp) end
 local ft=math.min(Duel.GetLocationCount(tp,LOCATION_MZONE),2)
 if not Duel.IsPlayerCanSpecialSummonCount(tp,2) then ft=math.min(ft,1) end
 if chk==0 then return ft>0 and Duel.IsExistingTarget(s.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local g=Duel.SelectTarget(tp,s.spfilter,tp,LOCATION_GRAVE,0,1,ft,nil,e,tp)
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,#g,0,0)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
 local g=Duel.GetTargetCards(e)
 if #g==0 or Duel.GetLocationCount(tp,LOCATION_MZONE)<#g then return end
 if #g>1 and not Duel.IsPlayerCanSpecialSummonCount(tp,#g) then return end
 for tc in g:Iter() do
  if Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP_DEFENSE) then
   local e1=Effect.CreateEffect(e:GetHandler())
   e1:SetType(EFFECT_TYPE_SINGLE)
   e1:SetCode(EFFECT_DISABLE)
   e1:SetReset(RESET_EVENT|RESETS_STANDARD)
   tc:RegisterEffect(e1)
   local e2=e1:Clone()
   e2:SetCode(EFFECT_DISABLE_EFFECT)
   tc:RegisterEffect(e2)
  end
 end
 Duel.SpecialSummonComplete()
end
function s.negcon(e,tp,eg,ep,ev,re,r,rp)
 return rp~=tp and re:IsMonsterEffect() and Duel.IsChainNegatable(ev)
end
function s.scfilter(c,mc,mg)
 return c:IsType(TYPE_SYNCHRO) and c:IsSynchroSummonable(mc,mg)
end
function s.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then
  local mg=Duel.GetMatchingGroup(Card.IsFaceup,tp,LOCATION_MZONE,0,nil)
  return Duel.IsExistingMatchingCard(s.scfilter,tp,LOCATION_EXTRA,0,1,nil,e:GetHandler(),mg)
 end
 Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
function s.negop(e,tp,eg,ep,ev,re,r,rp)
 if not Duel.NegateActivation(ev) then return end
 local c=e:GetHandler()
 if not c:IsRelateToEffect(e) or c:IsFacedown() or c:IsControler(1-tp) then return end
 local mg=Duel.GetMatchingGroup(Card.IsFaceup,tp,LOCATION_MZONE,0,nil)
 local g=Duel.GetMatchingGroup(s.scfilter,tp,LOCATION_EXTRA,0,nil,c,mg)
 if #g==0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local sc=g:Select(tp,1,1,nil):GetFirst()
 Duel.SynchroSummon(tp,sc,c,mg)
end
