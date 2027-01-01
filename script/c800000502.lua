--Chromatographagas
--Original creator supplied card; TCG implementation: Maren Vale
local s,id=GetID()
local CHEM=0x1a05
function s.initial_effect(c)
 local e1=Effect.CreateEffect(c)
 e1:SetDescription(aux.Stringid(id,0))
 e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e1:SetType(EFFECT_TYPE_IGNITION)
 e1:SetRange(LOCATION_HAND)
 e1:SetCountLimit(1,id)
 e1:SetCondition(s.con)
 e1:SetTarget(s.sptg)
 e1:SetOperation(s.spop)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,1))
 e2:SetCategory(CATEGORY_TOHAND|CATEGORY_REMOVE)
 e2:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
 e2:SetCode(EVENT_SPSUMMON_SUCCESS)
 e2:SetProperty(EFFECT_FLAG_DELAY|EFFECT_FLAG_CARD_TARGET)
 e2:SetCountLimit(1,{id,1})
 e2:SetTarget(s.rtg)
 e2:SetOperation(s.rop)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetDescription(aux.Stringid(id,2))
 e3:SetCategory(CATEGORY_TOHAND|CATEGORY_SEARCH)
 e3:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
 e3:SetCode(EVENT_BE_MATERIAL)
 e3:SetProperty(EFFECT_FLAG_DELAY)
 e3:SetCountLimit(1,{id,2})
 e3:SetCondition(s.matcon)
 e3:SetTarget(s.thtg)
 e3:SetOperation(s.thop)
 c:RegisterEffect(e3)
 -- Observe the pre-move group while this card is already in the GY.
 local pre=Effect.CreateEffect(c)
 pre:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
 pre:SetCode(EVENT_LEAVE_FIELD_P)
 pre:SetRange(LOCATION_GRAVE)
 pre:SetOperation(s.mark)
 c:RegisterEffect(pre)
 local e4=Effect.CreateEffect(c)
 e4:SetDescription(aux.Stringid(id,3))
 e4:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e4:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O)
 e4:SetCode(EVENT_LEAVE_FIELD)
 e4:SetRange(LOCATION_GRAVE)
 e4:SetProperty(EFFECT_FLAG_DELAY,EFFECT_FLAG2_CHECK_SIMULTANEOUS)
 e4:SetCountLimit(1,{id,3})
 e4:SetCondition(s.reccon)
 e4:SetTarget(s.sptg)
 e4:SetOperation(s.recop)
 c:RegisterEffect(e4)
end
s.listed_series={CHEM}
function s.con(e,tp) return Duel.GetMatchingGroupCount(function(c) return c:IsMonster() and c:IsSetCard(CHEM) end,tp,LOCATION_GRAVE,0,nil)>=3 end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
 local c=e:GetHandler()
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,tp,0)
end
function s.spop(e,tp)
 local c=e:GetHandler()
 if c:IsRelateToEffect(e) then Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP) end
end
function s.rtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return false end
 if chk==0 then return Duel.IsExistingTarget(Card.IsAbleToHand,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) and Duel.IsExistingTarget(aux.NecroValleyFilter(Card.IsAbleToRemove),tp,LOCATION_GRAVE,LOCATION_GRAVE,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)
 local g1=Duel.SelectTarget(tp,Card.IsAbleToHand,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
 local g2=Duel.SelectTarget(tp,aux.NecroValleyFilter(Card.IsAbleToRemove),tp,LOCATION_GRAVE,LOCATION_GRAVE,1,1,nil)
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,g1,1,0,0)
 Duel.SetOperationInfo(0,CATEGORY_REMOVE,g2,1,0,0)
end
function s.rop(e,tp)
 local g=Duel.GetTargetCards(e)
 local h=g:Filter(Card.IsLocation,nil,LOCATION_MZONE)
 local r=g:Filter(function(c) return c:IsLocation(LOCATION_GRAVE) and aux.NecroValleyFilter(aux.TRUE)(c) end,nil)
 -- Both were selected; "and" links simultaneous resolution, not a sequential prerequisite.
 if #h>0 and #r>0 and Duel.SendtoHand(h,nil,REASON_EFFECT)>0 then
  Duel.Remove(r,POS_FACEUP,REASON_EFFECT)
 end
end
function s.matcon(e,tp,eg,ep,ev,re,r,rp)
 local rc=e:GetHandler():GetReasonCard()
 return (r&REASON_FUSION)~=0 and rc and rc:IsAttribute(ATTRIBUTE_FIRE)
end
function s.thfilter(c) return c:IsLevelBelow(2) and c:IsAttribute(ATTRIBUTE_FIRE) and c:IsRace(RACE_PYRO|RACE_AQUA|RACE_THUNDER) and c:IsAbleToHand() end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.thfilter),tp,LOCATION_DECK|LOCATION_GRAVE,0,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK|LOCATION_GRAVE)
end
function s.thop(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.thfilter),tp,LOCATION_DECK|LOCATION_GRAVE,0,1,1,nil)
 if #g>0 and Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then Duel.ConfirmCards(1-tp,g) end
end
function s.left(c,tp)
 return c:IsPreviousLocation(LOCATION_MZONE) and c:IsPreviousControler(tp) and c:IsPreviousPosition(POS_FACEUP) and (c:GetPreviousAttributeOnField()&ATTRIBUTE_FIRE)~=0 and (c:GetPreviousTypeOnField()&TYPE_FUSION)~=0
end
function s.mark(e,tp,eg)
 if eg:IsExists(function(c) return c:IsControler(tp) and c:IsLocation(LOCATION_MZONE) and c:IsFaceup() and c:IsAttribute(ATTRIBUTE_FIRE) and c:IsType(TYPE_FUSION) end,1,nil) then
  e:GetHandler():RegisterFlagEffect(id,RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END,0,1)
 end
end
function s.reccon(e,tp,eg)
 local c=e:GetHandler()
 return c:GetFlagEffect(id)>0 and not eg:IsContains(c) and eg:IsExists(s.left,1,nil,tp)
end
function s.recop(e,tp)
 local c=e:GetHandler()
 if c:IsRelateToEffect(e) and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)>0 then
  local e1=Effect.CreateEffect(c)
  e1:SetType(EFFECT_TYPE_SINGLE)
  e1:SetCode(EFFECT_LEAVE_FIELD_REDIRECT)
  e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
  e1:SetReset(RESET_EVENT|RESETS_REDIRECT)
  e1:SetValue(LOCATION_REMOVED)
  c:RegisterEffect(e1,true)
 end
end
