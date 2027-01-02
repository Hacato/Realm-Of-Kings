--Ringshoku - Codexer of Evolution
local s,id=GetID()
local SET=0x8df
function s.initial_effect(c)
 c:EnableReviveLimit()
 Link.AddProcedure(c,s.matfilter,2)
 local e0=Effect.CreateEffect(c)
 e0:SetProperty(EFFECT_FLAG_UNCOPYABLE)
 e0:SetType(EFFECT_TYPE_FIELD)
 e0:SetCode(EFFECT_SPSUMMON_PROC)
 e0:SetRange(LOCATION_EXTRA)
 e0:SetCondition(s.linkcon)
 e0:SetOperation(s.linkop)
 e0:SetValue(SUMMON_TYPE_LINK)
 c:RegisterEffect(e0)
 local e1=Effect.CreateEffect(c)
 e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e1:SetType(EFFECT_TYPE_IGNITION)
 e1:SetRange(LOCATION_MZONE)
 e1:SetCountLimit(1,id)
 e1:SetTarget(s.target)
 e1:SetOperation(s.operation)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetCategory(CATEGORY_TODECK+CATEGORY_DRAW)
 e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
 e2:SetCode(EVENT_SPSUMMON_SUCCESS)
 e2:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
 e2:SetCountLimit(1,{id,1})
 e2:SetRange(LOCATION_MZONE)
 e2:SetCondition(s.sumcon)
 e2:SetTarget(s.thtg)
 e2:SetOperation(s.thop)
 c:RegisterEffect(e2)
 local e3=e2:Clone()
 e3:SetCode(EVENT_SUMMON_SUCCESS)
 c:RegisterEffect(e3)
 local e4=e2:Clone()
 e4:SetCode(EVENT_FLIP_SUMMON_SUCCESS)
 c:RegisterEffect(e4)
end
function s.matfilter(c,lc,sumtype,tp)
 return c:IsType(TYPE_PENDULUM,lc,sumtype,tp) and c:IsSetCard(SET,lc,sumtype,tp)
end
function s.pzfilter(c)
 return c:IsSetCard(SET) and c:IsType(TYPE_PENDULUM) and c:IsFaceup() and c:IsAbleToGrave()
end
function s.linkcon(e,c)
 if c==nil then return true end
 local tp=c:GetControler()
 local g=Duel.GetMatchingGroup(s.pzfilter,tp,LOCATION_PZONE,0,nil)
 if #g~=2 or Duel.GetLocationCountFromEx(tp,tp,nil,c)<=0 then return false end
 local s1,s2=g:GetFirst():GetScale(),g:GetNext():GetScale()
 return (s1==8 and s2==8) or s1+s2==8
end
function s.linkop(e,tp,eg,ep,ev,re,r,rp,c)
 local g=Duel.GetMatchingGroup(s.pzfilter,tp,LOCATION_PZONE,0,nil)
 c:SetMaterial(g)
 Duel.SendtoGrave(g,REASON_LINK|REASON_MATERIAL)
end
function s.filter(c,e,tp,zone)
 return c:IsSetCard(SET) and c:IsType(TYPE_PENDULUM) and (c:IsLocation(LOCATION_GRAVE) or c:IsFaceup())
  and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP,tp,zone)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then
  local zone=e:GetHandler():GetLinkedZone(tp)
  return zone~=0 and Duel.GetLocationCount(tp,LOCATION_MZONE,tp,LOCATION_REASON_TOFIELD,zone)>0
   and Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_EXTRA|LOCATION_GRAVE,0,1,nil,e,tp,zone)
 end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA|LOCATION_GRAVE)
end
function s.operation(e,tp)
 local c=e:GetHandler()
 if not c:IsRelateToEffect(e) then return end
 local zone=c:GetLinkedZone(tp)
 if zone==0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local g=Duel.SelectMatchingCard(tp,s.filter,tp,LOCATION_EXTRA|LOCATION_GRAVE,0,1,1,nil,e,tp,zone)
 if #g>0 then Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP,zone) end
end
function s.sumfil(c,g)
 return g:IsContains(c) and c:IsSetCard(SET) and c:IsType(TYPE_PENDULUM)
end
function s.sumcon(e,tp,eg,ep,ev,re,r,rp)
 return (not re or re:GetHandler()~=e:GetHandler()) and eg:IsExists(s.sumfil,1,nil,e:GetHandler():GetLinkedGroup())
end
function s.tdfilter(c)
 return c:IsSetCard(SET) and c:IsType(TYPE_MONSTER) and (c:IsLocation(LOCATION_GRAVE) or c:IsFaceup()) and c:IsAbleToDeck()
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_EXTRA|LOCATION_GRAVE) and s.tdfilter(chkc) end
 if chk==0 then return Duel.IsPlayerCanDraw(tp,1) and Duel.IsExistingTarget(s.tdfilter,tp,LOCATION_EXTRA|LOCATION_GRAVE,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 local g=Duel.SelectTarget(tp,s.tdfilter,tp,LOCATION_EXTRA|LOCATION_GRAVE,0,1,1,nil)
 Duel.SetOperationInfo(0,CATEGORY_TODECK,g,1,tp,0)
 Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
function s.thop(e,tp)
 local tc=Duel.GetFirstTarget()
 if tc and tc:IsRelateToEffect(e) and Duel.SendtoDeck(tc,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)>0 then Duel.Draw(tp,1,REASON_EFFECT) end
end
