--Hungry Kids Meal
local s,id=GetID()
local SET_HUNGRY=0x2816
local BURGER=30243636
function s.initial_effect(c)
 c:EnableReviveLimit()
 Xyz.AddProcedure(c,s.matfilter,3,2)
 local e1=Effect.CreateEffect(c)
 e1:SetDescription(aux.Stringid(id,0))
 e1:SetCategory(CATEGORY_TOHAND|CATEGORY_SEARCH)
 e1:SetType(EFFECT_TYPE_IGNITION)
 e1:SetRange(LOCATION_MZONE)
 e1:SetCountLimit(1,id)
 e1:SetCost(Cost.DetachFromSelf(2))
 e1:SetTarget(s.thtg)
 e1:SetOperation(s.thop)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,1))
 e2:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O)
 e2:SetProperty(EFFECT_FLAG_DELAY|EFFECT_FLAG_CARD_TARGET)
 e2:SetCode(EVENT_SPSUMMON_SUCCESS)
 e2:SetRange(LOCATION_MZONE)
 e2:SetCountLimit(1,{id,1})
 e2:SetCondition(s.matcon)
 e2:SetTarget(s.mattg)
 e2:SetOperation(s.matop)
 c:RegisterEffect(e2)
end
s.listed_names={BURGER}
s.listed_series={SET_HUNGRY}
function s.matfilter(c)
 return c:IsRace(RACE_WARRIOR) and c:IsAttribute(ATTRIBUTE_DARK)
end
function s.ritfilter(c)
 return c:IsType(TYPE_RITUAL) and (c:IsCode(BURGER) or c:IsSetCard(SET_HUNGRY))
end
function s.thfilter(c)
 return s.ritfilter(c) and c:IsAbleToHand()
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK|LOCATION_GRAVE,0,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK|LOCATION_GRAVE)
end
function s.thop(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.thfilter),tp,LOCATION_DECK|LOCATION_GRAVE,0,1,1,nil)
 if #g>0 then Duel.SendtoHand(g,nil,REASON_EFFECT) Duel.ConfirmCards(1-tp,g) end
end
function s.cfilter(c,tp)
 return c:IsControler(tp) and c:IsSummonType(SUMMON_TYPE_RITUAL) and s.ritfilter(c)
end
function s.matcon(e,tp,eg)
 return eg:IsExists(s.cfilter,1,nil,tp)
end
function s.ovfilter(c)
 return c:IsMonster() and c:IsSetCard(SET_HUNGRY)
end
function s.mattg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE) and s.ovfilter(chkc) end
 if chk==0 then return Duel.IsExistingTarget(s.ovfilter,tp,LOCATION_GRAVE,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_XMATERIAL)
 Duel.SelectTarget(tp,s.ovfilter,tp,LOCATION_GRAVE,0,1,1,nil)
end
function s.matop(e,tp)
 local c=e:GetHandler()
 local tc=Duel.GetFirstTarget()
 if c:IsFaceup() and c:IsRelateToEffect(e) and tc:IsRelateToEffect(e) and not tc:IsImmuneToEffect(e) then
  Duel.Overlay(c,tc,true)
 end
end
