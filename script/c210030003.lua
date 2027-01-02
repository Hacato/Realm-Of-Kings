--Royal Temple
local s,id=GetID()
function s.initial_effect(c)
 local e1=Effect.CreateEffect(c)
 e1:SetDescription(aux.Stringid(id,0))
 e1:SetCategory(CATEGORY_TOHAND|CATEGORY_SEARCH)
 e1:SetType(EFFECT_TYPE_ACTIVATE)
 e1:SetCode(EVENT_FREE_CHAIN)
 e1:SetTarget(s.searchtg)
 e1:SetOperation(s.activate)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_SINGLE)
 e2:SetCode(EFFECT_CHANGE_CODE)
 e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 e2:SetRange(LOCATION_FZONE)
 e2:SetValue(29762407)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetType(EFFECT_TYPE_FIELD)
 e3:SetCode(EFFECT_TRAP_ACT_IN_HAND)
 e3:SetRange(LOCATION_FZONE)
 e3:SetTargetRange(LOCATION_HAND,0)
 e3:SetCondition(s.actcon)
 e3:SetTarget(s.acttg)
 c:RegisterEffect(e3)
 local e4=Effect.CreateEffect(c)
 e4:SetDescription(aux.Stringid(id,1))
 e4:SetCategory(CATEGORY_TOGRAVE|CATEGORY_SPECIAL_SUMMON)
 e4:SetType(EFFECT_TYPE_IGNITION)
 e4:SetRange(LOCATION_FZONE)
 e4:SetCountLimit(1)
 e4:SetTarget(s.sptg)
 e4:SetOperation(s.spop)
 c:RegisterEffect(e4)
end
s.listed_names={29762407}
s.listed_series={SET_SERKET,SET_APOPHIS}
-- Native trap-monster identification uses the original Trap Card's Level/Attribute/Race metadata.
-- The local official databases were audited against self-summoning scripts, including modern Apophis,
-- Zoma, Tistina, Silhouhatte and Argostars. Keep legacy anime IDs lacking native metadata as explicit fallbacks.
function s.acttg(e,c)
 return (c:GetOriginalType()&(TYPE_TRAP|TYPE_CONTINUOUS))==(TYPE_TRAP|TYPE_CONTINUOUS)
  and (c:IsTrapMonster() or c:IsCode(100000212,511001590,50000113,50000289,800000033))
end
function s.thfilter(c) return c:IsSetCard(SET_SERKET) and c:IsAbleToHand() end
function s.searchtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 e:SetLabel(0)
 e:SetCategory(0)
 if Duel.GetFlagEffect(tp,id)==0 and Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then
  Duel.RegisterFlagEffect(tp,id,RESET_PHASE|PHASE_END,0,1)
  e:SetLabel(1)
  e:SetCategory(CATEGORY_TOHAND|CATEGORY_SEARCH)
  Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
 end
end
function s.activate(e,tp)
 if e:GetLabel()~=1 or not e:GetHandler():IsRelateToEffect(e) then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
 if #g>0 and Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then Duel.ConfirmCards(1-tp,g) end
end
function s.confilter(c,tp)
 return c:IsSummonType(SUMMON_TYPE_SPECIAL) and c:IsSummonLocation(LOCATION_EXTRA) and c:IsInMainMZone(tp)
end
function s.actcon(e)
 local tp=e:GetHandlerPlayer()
 return not Duel.IsExistingMatchingCard(s.confilter,tp,LOCATION_MZONE,0,1,nil,tp)
end
function s.spfilter(c,e,tp,sg)
 if not c:IsCanBeSpecialSummoned(e,0,tp,false,false) then return false end
 if c:IsLocation(LOCATION_EXTRA) then return Duel.GetLocationCountFromEx(tp,tp,sg,c)>0 end
 return Duel.GetMZoneCount(tp,sg)>0
end
function s.sendfilter(c,e,tp)
 return c:IsFaceup() and c:IsSetCard(SET_SERKET) and c:IsAttackAbove(4000) and c:IsAbleToGrave()
  and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_HAND|LOCATION_DECK|LOCATION_EXTRA,0,1,nil,e,tp,Group.FromCards(c,e:GetHandler()))
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return e:GetHandler():IsAbleToGrave() and Duel.IsExistingMatchingCard(s.sendfilter,tp,LOCATION_MZONE,0,1,nil,e,tp) end
 Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,2,tp,LOCATION_ONFIELD)
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND|LOCATION_DECK|LOCATION_EXTRA)
end
function s.spop(e,tp)
 local c=e:GetHandler()
 if not c:IsRelateToEffect(e) or not c:IsAbleToGrave() then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
 local g=Duel.SelectMatchingCard(tp,s.sendfilter,tp,LOCATION_MZONE,0,1,1,nil,e,tp)
 if #g==0 then return end
 local tc=g:GetFirst()
 g:AddCard(c)
 if Duel.SendtoGrave(g,REASON_EFFECT)~=2 or not c:IsLocation(LOCATION_GRAVE) or not tc:IsLocation(LOCATION_GRAVE) then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local sg=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_HAND|LOCATION_DECK|LOCATION_EXTRA,0,1,1,nil,e,tp,nil)
 if #sg>0 then Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP) end
end
