--Venom Garter
local s,id=GetID()
Duel.LoadScript("venom-archive.lua")
function s.initial_effect(c)
	--Excavate
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOHAND|CATEGORY_SEARCH|CATEGORY_TOGRAVE)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.con1)
	e1:SetTarget(s.thtg)
	e1:SetOperation(s.thop)
	c:RegisterEffect(e1)
	local e1x=e1:Clone()
	e1x:SetType(EFFECT_TYPE_QUICK_O)
	e1x:SetCode(EVENT_FREE_CHAIN)
	e1x:SetHintTiming(0,TIMING_END_PHASE)
	e1x:SetCondition(s.con2)
	c:RegisterEffect(e1x)
    --To deck
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_TODECK+CATEGORY_TOHAND+CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCountLimit(1,{id,1})
	e2:SetTarget(s.tdtg)
	e2:SetOperation(s.tdop)
	c:RegisterEffect(e2)
end
s.listed_series={0x50}
s.listed_names={54306223}
function s.con1(e,tp,eg,ep,ev,re,r,rp)
	return not Duel.IsPlayerAffectedByEffect(tp,210243003)
end
function s.con2(e,tp,eg,ep,ev,re,r,rp)
	return Duel.IsPlayerAffectedByEffect(tp,210243003)
end
function s.total(tp)
    local g=Duel.GetMatchingGroup(function(c) return c:IsRace(RACE_REPTILE) and (c:IsLocation(LOCATION_GRAVE) or c:IsFaceup()) end,tp,LOCATION_MZONE|LOCATION_GRAVE,0,nil)
    return g:GetClassCount(Card.GetCode)+3
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)>=s.total(tp) end
    Duel.SetPossibleOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
    if VenomArchive.Swamp(tp) then Duel.SetPossibleOperationInfo(0,CATEGORY_TOGRAVE,nil,s.total(tp),tp,LOCATION_DECK) end
end
function s.thfilter(c) return c:IsSetCard(0x50) and c:IsAbleToHand() end
function s.thop(e,tp,eg,ep,ev,re,r,rp)
    local ct=s.total(tp)
    if Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)<ct then return end
    Duel.ConfirmDecktop(tp,ct)
    local dg=Duel.GetDecktopGroup(tp,ct)
    Duel.DisableShuffleCheck()
    if dg:IsExists(s.thfilter,1,nil) and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
        local sg=dg:FilterSelect(tp,s.thfilter,1,1,nil)
        if Duel.SendtoHand(sg,nil,REASON_EFFECT)>0 then Duel.ConfirmCards(1-tp,sg) end
    end
    dg:Match(Card.IsLocation,nil,LOCATION_DECK)
    if #dg>0 then
        if VenomArchive.Swamp(tp) and Duel.SelectYesNo(tp,aux.Stringid(id,3)) then Duel.SendtoGrave(dg,REASON_EFFECT)
        else Duel.MoveToDeckBottom(dg) if #dg>1 then Duel.SortDeckbottom(tp,tp,#dg) end end
    end
end
function s.tdfilter(c)
	return c:IsRace(RACE_REPTILE) and c:IsAbleToDeck()
end
function s.tdtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and s.tdfilter(chkc) and chkc~=c end
	if chk==0 then return (c:IsAbleToHand() or (ft>0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false)))
		and Duel.IsExistingTarget(aux.NecroValleyFilter(s.tdfilter),tp,LOCATION_GRAVE,0,1,c) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
	local g=Duel.SelectTarget(tp,s.tdfilter,tp,LOCATION_GRAVE,0,1,1,c)
	Duel.SetOperationInfo(0,CATEGORY_TODECK,g,1,0,0)
end
function s.tdop(e,tp,eg,ep,ev,re,r,rp)
    local tc=Duel.GetFirstTarget()
    local c=e:GetHandler()
    if not tc or not tc:IsRelateToEffect(e) or aux.NecroValleyFilter(s.tdfilter)(tc)==false or Duel.SendtoDeck(tc,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)==0 or not tc:IsLocation(LOCATION_DECK|LOCATION_EXTRA) or not c:IsRelateToEffect(e) then return end
    local res=aux.ToHandOrElse(c,tp,function(c) return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end,function(c) return Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP) end,aux.Stringid(id,4))
    local g=Duel.GetMatchingGroup(Card.IsCanAddCounter,tp,LOCATION_MZONE,LOCATION_MZONE,nil,COUNTER_VENOM,1)
    if res and res>0 and VenomArchive.Swamp(tp) and #g>0 and Duel.SelectYesNo(tp,aux.Stringid(id,5)) then
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
        VenomArchive.Add(g:Select(tp,1,1,nil):GetFirst(),1,e)
    end
end
