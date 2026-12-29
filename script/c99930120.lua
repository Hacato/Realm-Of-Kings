--OTNN World Star Twintails
--Scripted by Hacato
local s,id=GetID()
function s.initial_effect(c)
  --Activate
  local e0=Effect.CreateEffect(c)
  e0:SetType(EFFECT_TYPE_ACTIVATE)
  e0:SetCode(EVENT_FREE_CHAIN)
  c:RegisterEffect(e0)

  -- ATK increase for OTNN with materials.
  local e1=Effect.CreateEffect(c)
  e1:SetType(EFFECT_TYPE_FIELD)
  e1:SetCode(EFFECT_UPDATE_ATTACK)
  e1:SetRange(LOCATION_FZONE)
  e1:SetTargetRange(LOCATION_MZONE,0)
  e1:SetTarget(function(e,c) return c:IsFaceup() and c:IsSetCard(0x993) and c:GetOverlayCount()>0 end)
  e1:SetValue(function(e,c) return c:GetRank()*100 end)
  c:RegisterEffect(e1)
  --(2) Attach on Special Summon
  local e2=Effect.CreateEffect(c)
  e2:SetDescription(aux.Stringid(id,0))
  e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
  e2:SetCode(EVENT_SPSUMMON_SUCCESS)
  e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
  e2:SetRange(LOCATION_FZONE)
  e2:SetCondition(s.attachcon)
  e2:SetTarget(s.attachtg)
  e2:SetOperation(s.attachop)
  c:RegisterEffect(e2)

  --(3) Special Summon OTNN Xyz if opponent controls more monsters
  local e3=Effect.CreateEffect(c)
  e3:SetDescription(aux.Stringid(id,1))
  e3:SetType(EFFECT_TYPE_IGNITION)
  e3:SetRange(LOCATION_FZONE)
  e3:SetCountLimit(1)
  e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
  e3:SetTarget(s.sptg)
  e3:SetOperation(s.spop)
  c:RegisterEffect(e3)

end

--(2) Attach on Special Summon
function s.attachconfilter(c,tp)
  return c:IsFaceup() and c:IsSetCard(0x993) and c:GetSummonPlayer()==tp and c:GetSummonType()==SUMMON_TYPE_XYZ
end
function s.attachcon(e,tp,eg,ep,ev,re,r,rp)
  return eg:IsExists(s.attachconfilter,1,nil,tp)
end
function s.attachfilter(c)
  return c:IsFaceup() and c:IsSetCard(0x993) and c:IsType(TYPE_XYZ)
end
function s.attachmatfilter(c)
  return c:IsRace(RACE_WARRIOR) and c:IsAbleToChangeControler()
end
function s.attachtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
  if chk==0 then
    return Duel.IsExistingTarget(s.attachfilter,tp,LOCATION_MZONE,0,1,nil)
      and Duel.IsExistingMatchingCard(s.attachmatfilter,tp,LOCATION_HAND+LOCATION_DECK,0,1,nil)
  end
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
  Duel.SelectTarget(tp,s.attachfilter,tp,LOCATION_MZONE,0,1,1,nil)
end
function s.attachop(e,tp,eg,ep,ev,re,r,rp)
  if not e:GetHandler():IsRelateToEffect(e) then return end
  local tc=Duel.GetFirstTarget()
  if tc:IsFaceup() and tc:IsRelateToEffect(e) and not tc:IsImmuneToEffect(e) then
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_XMATERIAL)
    local g=Duel.SelectMatchingCard(tp,s.attachmatfilter,tp,LOCATION_HAND+LOCATION_DECK,0,1,1,nil)
    if #g>0 then
      local ac=g:GetFirst();local atk=math.max(0,ac:GetAttack())
      Duel.Overlay(tc,g,true)
      if ac:GetOverlayTarget()~=tc then return end
      local e1=Effect.CreateEffect(e:GetHandler())
      e1:SetType(EFFECT_TYPE_SINGLE)
      e1:SetCode(EFFECT_UPDATE_ATTACK)
      e1:SetReset(RESET_EVENT+0x1ff0000+RESET_PHASE+PHASE_END)
      e1:SetValue(math.floor(atk/2))
      tc:RegisterEffect(e1)
    end
  end
end

--(3) Special Summon OTNN Xyz
function s.xyzfilter(c,e,tp)
  return c:IsSetCard(0x993) and c:IsType(TYPE_XYZ) and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_XYZ,tp,false,false)
end
function s.movefilter(c,e,tp)
 return c:IsFaceup() and c:GetSequence()>=5 and c:IsLocation(LOCATION_MZONE) and c:IsControler(tp)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return s.movefilter(chkc,e,tp) end
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingTarget(s.movefilter,tp,LOCATION_MZONE,0,1,nil,e,tp) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
 Duel.SelectTarget(tp,s.movefilter,tp,LOCATION_MZONE,0,1,1,nil,e,tp)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
 local tc=Duel.GetFirstTarget()
 if not tc or not tc:IsRelateToEffect(e) or tc:GetSequence()<5 or Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOZONE)
 local zone=Duel.SelectDisableField(tp,1,LOCATION_MZONE,0,0x60)
 if zone==0 or not Duel.MoveSequence(tc,math.floor(math.log(zone,2))) then return end
 if Duel.GetLocationCountFromEx(tp)<=0 or not Duel.IsExistingMatchingCard(s.xyzfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp) or not Duel.SelectYesNo(tp,aux.Stringid(id,1)) then return end
 Duel.BreakEffect()
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local sc=Duel.SelectMatchingCard(tp,s.xyzfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp):GetFirst()
 if sc and Duel.SpecialSummon(sc,SUMMON_TYPE_XYZ,tp,tp,false,false,POS_FACEUP)>0 then sc:CompleteProcedure() end
end
