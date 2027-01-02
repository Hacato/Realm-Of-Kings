--Grimmsnarl - Yell
local s,id=GetID()
function s.initial_effect(c)
 c:EnableReviveLimit()
 Xyz.AddProcedure(c,aux.FilterBoolFunction(Card.IsAttribute,ATTRIBUTE_DARK),7,2)
 local e1=Effect.CreateEffect(c)
 e1:SetDescription(aux.Stringid(id,0))
 e1:SetCategory(CATEGORY_NEGATE)
 e1:SetType(EFFECT_TYPE_QUICK_O)
 e1:SetCode(EVENT_CHAINING)
 e1:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
 e1:SetRange(LOCATION_MZONE)
 e1:SetCountLimit(1,{id,0})
 e1:SetCondition(s.negcon)
 e1:SetCost(s.negcost)
 e1:SetTarget(s.negtg)
 e1:SetOperation(s.negop)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,1))
 e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
 e2:SetCode(EVENT_TO_GRAVE)
 e2:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DELAY)
 e2:SetCountLimit(1,{id,1})
 e2:SetCondition(function(e,tp) return Duel.IsTurnPlayer(1-tp) end)
 e2:SetTarget(s.sptg)
 e2:SetOperation(s.spop)
 c:RegisterEffect(e2)
end
function s.negcon(e,tp,eg,ep,ev,re,r,rp)
 return rp==1-tp and re:IsActiveType(TYPE_MONSTER) and Duel.IsChainNegatable(ev) and not e:GetHandler():IsStatus(STATUS_BATTLE_DESTROYED)
end
function s.negcost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,2,REASON_COST) end
 e:GetHandler():RemoveOverlayCard(tp,2,2,REASON_COST)
end
function s.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
end
function s.negop(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler()
 local rc=re:GetHandler()
 if Duel.NegateActivation(ev) and c:IsRelateToEffect(e) and c:IsFaceup() and c:IsType(TYPE_XYZ)
  and rc~=c and rc:IsRelateToEffect(re) and not rc:IsImmuneToEffect(e) and not rc:IsType(TYPE_TOKEN)
  and (not rc:IsMonster() or rc:IsCanBeXyzMaterial(c,tp,REASON_EFFECT)) then
  rc:CancelToGrave()
  Duel.Overlay(c,rc,true)
 end
end
function s.upfilter(c,e,tp,mc)
 return c:IsType(TYPE_XYZ) and c:IsAttribute(ATTRIBUTE_DARK) and c:GetRace()==mc:GetRace()
  and c:IsRank(mc:GetRank()+1) and Duel.GetLocationCountFromEx(tp,tp,mc,c)>0
  and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_XYZ,tp,false,false)
  and (not mc:IsLocation(LOCATION_MZONE) or mc:IsCanBeXyzMaterial(c,tp))
end
function s.spfilter(c,e,tp)
 return c:IsAttribute(ATTRIBUTE_DARK) and c:IsType(TYPE_XYZ) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
  and Duel.IsExistingMatchingCard(s.upfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,c)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and s.spfilter(chkc,e,tp) end
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingTarget(s.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local g=Duel.SelectTarget(tp,s.spfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,tp,LOCATION_GRAVE)
 Duel.SetPossibleOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
 local tc=Duel.GetFirstTarget()
 if not tc or not tc:IsRelateToEffect(e) or Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)==0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local sc=Duel.SelectMatchingCard(tp,s.upfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp,tc):GetFirst()
 if not sc then return end
 sc:SetMaterial(Group.FromCards(tc))
 Duel.Overlay(sc,tc,false)
 if Duel.SpecialSummon(sc,SUMMON_TYPE_XYZ,tp,tp,false,false,POS_FACEUP)>0 then sc:CompleteProcedure() end
end
