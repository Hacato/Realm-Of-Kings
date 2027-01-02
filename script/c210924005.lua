--Silent Ninja
local s,id=GetID()
Duel.LoadScript('legacy-silent-text.lua')
s.listed_series={SET_SILENT_SWORDSMAN,SET_SILENT_MAGICIAN}
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetCategory(CATEGORY_REMOVE|CATEGORY_POSITION)
 e:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_F)
 e:SetCode(EVENT_SUMMON_SUCCESS)
 e:SetProperty(EFFECT_FLAG_DELAY)
 e:SetTarget(s.rmtg)
 e:SetOperation(s.rmop)
 c:RegisterEffect(e)
 local e2=Effect.CreateEffect(c)
 e2:SetCategory(CATEGORY_REMOVE|CATEGORY_TOHAND|CATEGORY_SEARCH)
 e2:SetType(EFFECT_TYPE_QUICK_O)
 e2:SetCode(EVENT_CHAINING)
 e2:SetRange(LOCATION_MZONE)
 e2:SetCountLimit(1)
 e2:SetCondition(s.bancon)
 e2:SetTarget(s.bantg)
 e2:SetOperation(s.banop)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e3:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
 e3:SetProperty(EFFECT_FLAG_DELAY)
 e3:SetCode(EVENT_DESTROYED)
 e3:SetCondition(s.spcon)
 e3:SetTarget(s.sptg)
 e3:SetOperation(s.spop)
 c:RegisterEffect(e3)
end
function s.rmtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,1-tp,LOCATION_MZONE)
 Duel.SetPossibleOperationInfo(0,CATEGORY_POSITION,e:GetHandler(),1,tp,LOCATION_MZONE)
end
function s.temporarily(e,tp,tc)
 if not tc or Duel.Remove(tc,0,REASON_EFFECT|REASON_TEMPORARY)==0 then return false end
 if not tc:IsLocation(LOCATION_REMOVED) then return true end
 local fid=tc:GetFieldID()
 tc:RegisterFlagEffect(id,RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END,0,1,fid)
 local er=Effect.CreateEffect(e:GetHandler())
 er:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
 er:SetCode(EVENT_PHASE|PHASE_END)
 er:SetReset(RESET_PHASE|PHASE_END)
 er:SetLabelObject(tc)
 er:SetLabel(fid)
 er:SetCountLimit(1)
 er:SetCondition(s.retcon)
 er:SetOperation(s.retop)
 Duel.RegisterEffect(er,tp)
 return true
end
function s.retcon(e)
 local c=e:GetLabelObject()
 return c:IsLocation(LOCATION_REMOVED) and c:GetFlagEffect(id)>0 and c:GetFlagEffectLabel(id)==e:GetLabel()
end
function s.retop(e) Duel.ReturnToField(e:GetLabelObject()) end
function s.rmop(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
 local tc=Duel.SelectMatchingCard(tp,Card.IsAbleToRemove,tp,0,LOCATION_MZONE,1,1,nil):GetFirst()
 if s.temporarily(e,tp,tc) then
  local c=e:GetHandler()
  if c:IsRelateToEffect(e) then Duel.ChangePosition(c,POS_FACEUP_DEFENSE) end
 end
end
function s.bancon(e,tp,eg,ep,ev,re) return re:GetHandler()~=e:GetHandler() and re:IsMonsterEffect() end
function s.thfilter(c) return SilentArchiveText.Monster(c) and not c:IsCode(id) and c:IsAbleToHand() end
function s.bantg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return e:GetHandler():IsAbleToRemove() end
 Duel.SetOperationInfo(0,CATEGORY_REMOVE,e:GetHandler(),1,tp,LOCATION_MZONE)
 if Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) then Duel.SetPossibleOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK) end
end
function s.banop(e,tp)
 local c=e:GetHandler()
 if not c:IsFaceup() or not c:IsRelateToEffect(e) or not s.temporarily(e,tp,c) then return end
 local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.thfilter),tp,LOCATION_DECK|LOCATION_GRAVE,0,nil)
 if #g>0 and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
  local sg=g:Select(tp,1,1,nil)
  if Duel.SendtoHand(sg,nil,REASON_EFFECT)>0 then Duel.ConfirmCards(1-tp,sg) end
 end
end
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler()
 return c:IsReason(REASON_BATTLE) or (c:IsReason(REASON_EFFECT) and rp~=c:GetOwner() and c:IsPreviousControler(c:GetOwner()))
end
function s.spfilter(c,e,tp) return SilentArchiveText.Monster(c) and c:IsCanBeSpecialSummoned(e,0,tp,true,false) end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_HAND,0,1,nil,e,tp) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND)
end
function s.spop(e,tp)
 if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_HAND,0,1,1,nil,e,tp)
 if #g>0 then Duel.SpecialSummon(g,0,tp,tp,true,false,POS_FACEUP) end
end
