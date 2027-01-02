--Freya, Lady of the Aesir
local s,id=GetID()
function s.initial_effect(c)
	--link summon
	c:EnableReviveLimit()
	Link.AddProcedure(c,aux.FilterBoolFunctionEx(Card.IsSetCard,0x42),3,3)
    --Banish and summon
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCondition(s.spcon)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
    --Must attack
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetRange(LOCATION_MZONE)
	e2:SetTargetRange(0,LOCATION_MZONE)
	e2:SetCode(EFFECT_MUST_ATTACK)
    e2:SetCondition(s.macon)
	c:RegisterEffect(e2)
    --Double damage
    local e3=Effect.CreateEffect(c)
    e3:SetType(EFFECT_TYPE_FIELD)
    e3:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
    e3:SetCode(EFFECT_CHANGE_DAMAGE)
    e3:SetRange(LOCATION_MZONE)
    e3:SetTargetRange(0,1)
    e3:SetCondition(s.ddcon)
    e3:SetValue(s.val)
    c:RegisterEffect(e3)
    --Special summon
	local e4=Effect.CreateEffect(c)
	e4:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e4:SetType(EFFECT_TYPE_IGNITION)
    e4:SetProperty(0)
	e4:SetRange(LOCATION_MZONE)
    e4:SetCondition(s.spcon2)
	e4:SetTarget(s.sptg2)
	e4:SetOperation(s.spop2)
	c:RegisterEffect(e4)
end
s.listed_series={0x42,0x4b}
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_LINK)
end
function s.remcheck1(sg,e,tp,mg)
	return sg:GetClassCount(Card.GetLocation)==#sg and sg:GetSum(Card.GetLevel)==10
        and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,sg)
end
function s.filter(c)
    return c:IsSetCard(0x42) and c:IsType(TYPE_MONSTER) and c:HasLevel() and c:IsAbleToRemove() and not (c:IsLocation(LOCATION_GRAVE) and c:IsHasEffect(EFFECT_NECRO_VALLEY))
end
function s.spfilter(c,e,tp)
    return c:IsSetCard(0x4b) and c:IsType(TYPE_SYNCHRO) and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_SYNCHRO,tp,false,false)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
 local g=Duel.GetMatchingGroup(s.filter,tp,LOCATION_HAND+LOCATION_DECK+LOCATION_GRAVE,0,nil)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and aux.SelectUnselectGroup(g,e,tp,3,3,s.remcheck1,0) end
 Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,3,tp,LOCATION_HAND+LOCATION_DECK+LOCATION_GRAVE)
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
 local g=Duel.GetMatchingGroup(s.filter,tp,LOCATION_HAND+LOCATION_DECK+LOCATION_GRAVE,0,nil)
 if not aux.SelectUnselectGroup(g,e,tp,3,3,s.remcheck1,0) then return end
 local rg=aux.SelectUnselectGroup(g,e,tp,3,3,s.remcheck1,1,tp,HINTMSG_REMOVE)
 if #rg==3 and Duel.Remove(rg,POS_FACEUP,REASON_EFFECT)==3 then
  if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
  local sg=Duel.GetMatchingGroup(s.spfilter,tp,LOCATION_EXTRA,0,nil,e,tp)
  if #sg==0 then return end
  Duel.BreakEffect()
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
  local tc=sg:Select(tp,1,1,nil):GetFirst()
  if Duel.SpecialSummon(tc,SUMMON_TYPE_SYNCHRO,tp,tp,false,false,POS_FACEUP)>0 then tc:CompleteProcedure() end
 end
end
function s.confilter(c)
    return c:IsSetCard(0x4b) and c:IsType(TYPE_SYNCHRO) and c:IsFaceup()
end
function s.macon(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    local g=c:GetLinkedGroup()
	return g:IsExists(s.confilter,1,nil)
end
function s.ddcon(e,tp)
 return e:GetHandler():GetLinkedGroup():Filter(s.confilter,nil):GetClassCount(Card.GetCode)>=2
end
function s.val(e,re,val,r,rp,rc)
 return (r&(REASON_BATTLE+REASON_EFFECT))~=0 and val*2 or val
end
function s.spcon2(e,tp)
 local c=e:GetHandler()
 return c:GetFlagEffect(id)==0 and c:GetLinkedGroup():Filter(s.confilter,nil):GetClassCount(Card.GetCode)>=3
end
function s.legal(c,e,tp,p)
 return Duel.GetLocationCount(p,LOCATION_MZONE)>0 and c:IsCanBeSpecialSummoned(e,0,tp,true,false,POS_FACEUP_DEFENSE,p)
end
function s.spfilter2(c,e,tp)
 return c:IsSetCard(SET_NORDIC) and c:IsMonster() and (s.legal(c,e,tp,tp) or s.legal(c,e,tp,1-tp))
end
function s.pair(g,e,tp)
 if g:GetClassCount(Card.GetCode)~=2 then return false end
 local a,b=g:GetFirst(),g:GetNext()
 for p=0,1 do for q=0,1 do
  if (p~=q or Duel.GetLocationCount(p,LOCATION_MZONE)>=2) and s.legal(a,e,tp,p) and s.legal(b,e,tp,q) then return true end
 end end
 return false
end
function s.sptg2(e,tp,eg,ep,ev,re,r,rp,chk)
 local g=Duel.GetMatchingGroup(s.spfilter2,tp,LOCATION_HAND+LOCATION_DECK,0,nil,e,tp)
 if chk==0 then return not Duel.IsPlayerAffectedByEffect(tp,CARD_BLUEEYES_SPIRIT) and aux.SelectUnselectGroup(g,e,tp,2,2,s.pair,0) end
 e:GetHandler():RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD,0,1)
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,2,tp,LOCATION_HAND+LOCATION_DECK)
end
function s.spop2(e,tp,eg,ep,ev,re,r,rp)
 if Duel.IsPlayerAffectedByEffect(tp,CARD_BLUEEYES_SPIRIT) then return end
 local g=Duel.GetMatchingGroup(s.spfilter2,tp,LOCATION_HAND+LOCATION_DECK,0,nil,e,tp)
 if not aux.SelectUnselectGroup(g,e,tp,2,2,s.pair,0) then return end
 local sg=aux.SelectUnselectGroup(g,e,tp,2,2,s.pair,1,tp,HINTMSG_SPSUMMON)
 local a,b=sg:GetFirst(),sg:GetNext()
 local opts={}
 for p=0,1 do for q=0,1 do
  if (p~=q or Duel.GetLocationCount(p,LOCATION_MZONE)>=2) and s.legal(a,e,tp,p) and s.legal(b,e,tp,q) then opts[#opts+1]={p,q} end
 end end
 local pchoice={}
 for _,o in ipairs(opts) do pchoice[o[1]]=true end
 local p=pchoice[tp] and tp or 1-tp
 if pchoice[0] and pchoice[1] then p=Duel.SelectOption(tp,aux.Stringid(id,1),aux.Stringid(id,2))==0 and tp or 1-tp end
 local qchoice={}
 for _,o in ipairs(opts) do if o[1]==p then qchoice[o[2]]=true end end
 local q=qchoice[tp] and tp or 1-tp
 if qchoice[0] and qchoice[1] then q=Duel.SelectOption(tp,aux.Stringid(id,1),aux.Stringid(id,2))==0 and tp or 1-tp end
 for _,v in ipairs({{a,p},{b,q}}) do
  if Duel.SpecialSummonStep(v[1],0,tp,v[2],true,false,POS_FACEUP_DEFENSE) then
   local e1=Effect.CreateEffect(e:GetHandler())
   e1:SetDescription(3312)
   e1:SetType(EFFECT_TYPE_SINGLE)
   e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_CLIENT_HINT)
   e1:SetCode(EFFECT_CANNOT_BE_LINK_MATERIAL)
   e1:SetValue(1)
   e1:SetReset(RESET_EVENT+RESETS_STANDARD)
   v[1]:RegisterEffect(e1,true)
  end
 end
 Duel.SpecialSummonComplete()
end
