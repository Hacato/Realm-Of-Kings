--Graysight the Grayscale Oculus
local s,id=GetID()
local SET_GRAYSCALE=0x2410
s.listed_series={SET_GRAYSCALE}
s.listed_names={800000333}
function s.initial_effect(c)
 local e0=Effect.CreateEffect(c)
 e0:SetType(EFFECT_TYPE_SINGLE)
 e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_UNCOPYABLE)
 e0:SetCode(EFFECT_CANNOT_BE_XYZ_MATERIAL)
 e0:SetValue(s.xyzlimit)
 c:RegisterEffect(e0)
 local e1=e0:Clone()
 e1:SetCode(EFFECT_CANNOT_BE_LINK_MATERIAL)
 e1:SetValue(s.linklimit)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,0))
 e2:SetCategory(CATEGORY_TOHAND|CATEGORY_SEARCH)
 e2:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
 e2:SetCode(EVENT_SUMMON_SUCCESS)
 e2:SetProperty(EFFECT_FLAG_DELAY)
 e2:SetCountLimit(1,id)
 e2:SetTarget(s.thtg)
 e2:SetOperation(s.thop)
 c:RegisterEffect(e2)
 local e3=e2:Clone()
 e3:SetCode(EVENT_SPSUMMON_SUCCESS)
 c:RegisterEffect(e3)
 local e4=Effect.CreateEffect(c)
 e4:SetDescription(aux.Stringid(id,2))
 e4:SetCategory(CATEGORY_SET)
 e4:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
 e4:SetCode(EVENT_TO_GRAVE)
 e4:SetProperty(EFFECT_FLAG_DELAY)
 e4:SetCountLimit(1,{id,1})
 e4:SetCondition(s.setcon)
 e4:SetTarget(s.settg)
 e4:SetOperation(s.setop)
 c:RegisterEffect(e4)
end
function s.xyzlimit(e,c)
 return c and not (c:IsSetCard(SET_GRAYSCALE) and c:IsType(TYPE_XYZ))
end
function s.linklimit(e,c)
 return c and not (c:IsSetCard(SET_GRAYSCALE) and c:IsType(TYPE_LINK))
end
function s.thfilter(c)
 return c:IsSetCard(SET_GRAYSCALE) and c:IsType(TYPE_MONSTER) and c:IsLevel(8) and c:IsAbleToHand()
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function s.thop(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
 if #g==0 or Duel.SendtoHand(g,nil,REASON_EFFECT)==0 then return end
 Duel.ConfirmCards(1-tp,g)
 local c=e:GetHandler()
 if c:IsRelateToEffect(e) and c:IsFaceup() and c:GetLevel()~=8 and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then
  local e1=Effect.CreateEffect(c)
  e1:SetType(EFFECT_TYPE_SINGLE)
  e1:SetCode(EFFECT_CHANGE_LEVEL)
  e1:SetValue(8)
  e1:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END)
  c:RegisterEffect(e1)
 end
end
function s.controlfilter(c)
 return c:IsFaceup() and c:IsSetCard(SET_GRAYSCALE) and c:IsType(TYPE_MONSTER)
end
function s.setcon(e,tp)
 return e:GetHandler():IsPreviousLocation(LOCATION_DECK)
  and Duel.IsExistingMatchingCard(s.controlfilter,tp,LOCATION_MZONE,0,1,nil)
end
function s.setfilter(c)
 return c:IsCode(800000333) and c:IsSSetable()
end
function s.settg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.setfilter,tp,LOCATION_DECK,0,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_SET,nil,1,tp,LOCATION_DECK)
end
function s.setop(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
 local g=Duel.SelectMatchingCard(tp,s.setfilter,tp,LOCATION_DECK,0,1,1,nil)
 if #g>0 then Duel.SSet(tp,g) end
end
